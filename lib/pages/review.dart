import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/misc/util.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/widgets/review/ready_check.dart';
import 'package:vocab_trainer_app/widgets/review/session_summary.dart';
import 'package:vocab_trainer_app/widgets/review/term_reviewer.dart';

enum ReviewState { READY, ACTIVE, FINISHED }

class Review extends StatefulWidget {
  final List<Term> termsToReview;
  final ReviewMode mode;
  final PromptDirection direction;
  final bool affectSchedule;
  final bool skipReadyCheck;

  const Review(
    this.termsToReview, {
    super.key,
    this.mode = ReviewMode.scheduled,
    this.direction = PromptDirection.termToDef,
    this.affectSchedule = true,
    this.skipReadyCheck = false,
  });

  @override
  State<Review> createState() => _ReviewingState();
}

class _ReviewingState extends State<Review> {
  final DBHelper _db = DBHelper();
  final SPHelper _sp = SPHelper();
  final Random _random = Random();

  ReviewState _state = ReviewState.READY;
  final List<Term> _unfinished = [];
  final List<Term> _missedTerms = [];
  Term? _currentTerm;
  bool _currentPromptIsTermToDef = true;
  PromptDirection _direction = PromptDirection.termToDef;

  int _totalCount = 0;
  int _completedCount = 0;
  int _correctCount = 0;
  int _missedCount = 0;
  int _overriddenCount = 0;

  @override
  void initState() {
    super.initState();
    _direction = widget.direction;
    _unfinished.addAll(widget.termsToReview);
    if (widget.skipReadyCheck) {
      _unfinished.shuffle();
      _totalCount = _unfinished.length;
      if (_unfinished.isEmpty) {
        _state = ReviewState.FINISHED;
      } else {
        _state = ReviewState.ACTIVE;
        _advanceToNextTerm();
      }
    }
  }

  bool _pickDirection() {
    switch (_direction) {
      case PromptDirection.termToDef:
        return true;
      case PromptDirection.defToTerm:
        return false;
      case PromptDirection.mixed:
        return _random.nextBool();
    }
  }

  void _advanceToNextTerm() {
    if (_unfinished.isEmpty) {
      setState(() {
        _currentTerm = null;
        _state = ReviewState.FINISHED;
      });
      return;
    }
    setState(() {
      _state = ReviewState.ACTIVE;
      _currentTerm = _unfinished.removeLast();
      _currentPromptIsTermToDef = _pickDirection();
    });
  }

  Future<void> _handleResult({
    required bool isCorrect,
    required bool wasOverridden,
  }) async {
    final term = _currentTerm;
    if (term == null) return;

    if (isCorrect) {
      _correctCount++;
      if (wasOverridden) _overriddenCount++;
      term.successfulAttempts++;
      if (widget.affectSchedule) {
        if (term.scheduleIndex < _sp.schedule.length) {
          term.scheduleIndex++;
        }
        term.lastChecked = standardizeTime(DateTime.now());
      }
    } else {
      _missedCount++;
      _missedTerms.add(term);
      term.failedAttempts++;
      if (widget.affectSchedule) {
        if (_sp.resetAfterMiss) {
          term.scheduleIndex = 0;
        }
        term.lastChecked = standardizeTime(DateTime.now());
      }
    }

    _completedCount++;
    await _db.updateTerm(term);
    if (mounted) {
      Provider.of<TermListModel>(context, listen: false).updateTerm(term);
    }
    _advanceToNextTerm();
  }

  void _handleSkip() {
    final term = _currentTerm;
    if (term == null) return;
    _unfinished.insert(0, term);
    _advanceToNextTerm();
  }

  void _practiceMissed() {
    Navigator.pushReplacement<void, void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Review(
          List<Term>.from(_missedTerms),
          mode: ReviewMode.freePlay,
          direction: _direction,
          affectSchedule: false,
          skipReadyCheck: true,
        ),
      ),
    );
  }

  String _appBarTitle() {
    if (_state == ReviewState.FINISHED) return 'Session Summary';
    final label =
        widget.mode == ReviewMode.freePlay ? 'Free Play' : 'Practice';
    if (_state == ReviewState.ACTIVE && _totalCount > 0) {
      final currentNum = (_completedCount + 1).clamp(1, _totalCount);
      return '$label · $currentNum / $_totalCount';
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _state == ReviewState.FINISHED
        ? 1.0
        : (_totalCount == 0 ? 0.0 : _completedCount / _totalCount);
    final barColor = _state == ReviewState.FINISHED
        ? ThemeColors.green
        : (widget.mode == ReviewMode.freePlay
            ? ThemeColors.blue
            : ThemeColors.secondary);

    return Scaffold(
      backgroundColor: ThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: ThemeColors.surface(context),
        elevation: 0,
        centerTitle: true,
        title: Text(
          _appBarTitle(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: ThemeColors.onSurface(context),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: ThemeColors.onSurface(context),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_state != ReviewState.READY)
            LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: ThemeColors.isDark(context)
                  ? ThemeColors.darkBorder
                  : ThemeColors.black.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          Expanded(
            child: Center(
              child: Builder(
                builder: (context) {
                  if (_state == ReviewState.READY) {
                    return ReadyCheck(
                      availableTerms: _unfinished,
                      onStart: (selectedTerms, direction) {
                        _direction = direction;
                        _unfinished
                          ..clear()
                          ..addAll(selectedTerms);
                        _totalCount = _unfinished.length;
                        _advanceToNextTerm();
                      },
                    );
                  }
                  if (_state == ReviewState.ACTIVE && _currentTerm != null) {
                    final model =
                        Provider.of<TermListModel>(context, listen: false);
                    final setNames = _currentTerm!.setIds
                        .map(model.getSetName)
                        .where((name) => name.isNotEmpty)
                        .toList();
                    return TermReviewer(
                      key: ObjectKey(_currentTerm),
                      term: _currentTerm!,
                      mode: widget.mode,
                      promptIsTermToDef: _currentPromptIsTermToDef,
                      setNames: setNames,
                      affectSchedule: widget.affectSchedule,
                      onResult: _handleResult,
                      onSkip: _handleSkip,
                    );
                  }
                  final model =
                      Provider.of<TermListModel>(context, listen: false);
                  return SessionSummary(
                    correctCount: _correctCount,
                    missedCount: _missedCount,
                    overriddenCount: _overriddenCount,
                    missedTerms: _missedTerms,
                    getSetName: model.getSetName,
                    onPracticeMissed: _practiceMissed,
                    onDone: () => Navigator.pop(context),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
