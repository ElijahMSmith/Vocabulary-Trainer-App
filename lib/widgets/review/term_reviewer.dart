import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';

class TermReviewer extends StatefulWidget {
  final Term term;
  final ReviewMode mode;
  final bool promptIsTermToDef;
  final List<String> setNames;
  final bool affectSchedule;
  final void Function({required bool isCorrect, required bool wasOverridden})
      onResult;
  final VoidCallback onSkip;

  const TermReviewer({
    super.key,
    required this.term,
    required this.mode,
    required this.promptIsTermToDef,
    required this.setNames,
    required this.affectSchedule,
    required this.onResult,
    required this.onSkip,
  });

  @override
  State<TermReviewer> createState() => _TermReviewerState();
}

class _TermReviewerState extends State<TermReviewer> {
  final TextEditingController _translationInput = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final SPHelper _sp = SPHelper();

  bool _submitted = false;
  bool _isCorrect = false;
  String _typedAnswer = '';

  @override
  void dispose() {
    _translationInput.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  TermItem get _promptItem =>
      widget.promptIsTermToDef ? widget.term.term : widget.term.definition;

  TermItem get _answerItem =>
      widget.promptIsTermToDef ? widget.term.definition : widget.term.term;

  void _checkAnswer() {
    final typed = _translationInput.text.trim();
    if (typed.isEmpty) return;

    final expected = _answerItem.item.trim();
    final matches = _sp.caseSensitiveGrading
        ? typed == expected
        : typed.toLowerCase() == expected.toLowerCase();

    _inputFocus.unfocus();
    setState(() {
      _typedAnswer = typed;
      _isCorrect = matches;
      _submitted = true;
    });
  }

  String _nextSchedulePreview({required bool correct}) {
    if (!widget.affectSchedule) return 'Schedule unchanged in Free Play.';
    final schedule = _sp.schedule;
    if (correct) {
      final nextIndex = widget.term.scheduleIndex + 1;
      if (nextIndex >= schedule.length) return 'Marked as learned!';
      final days = schedule[nextIndex];
      return 'Next review in $days ${days == 1 ? "day" : "days"}.';
    }
    if (_sp.resetAfterMiss) {
      return 'Next review reset to Day ${schedule.isNotEmpty ? schedule.first : 0}.';
    }
    return 'Schedule unchanged on miss.';
  }

  @override
  Widget build(BuildContext context) {
    final isFreePlay = widget.mode == ReviewMode.freePlay;
    final onSurface = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final blue = ThemeColors.accentBlue(context);
    final green = ThemeColors.accentGreen(context);
    final red = ThemeColors.accentRed(context);
    final modeColor =
        isFreePlay ? blue : ThemeColors.accentPurple(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: modeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isFreePlay ? 'Free Play' : 'Scheduled',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              if (widget.setNames.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final name in widget.setNames.take(3))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: blue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: blue.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: blue,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Toast.info('Audio playback coming soon', context);
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: modeColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: ThemeColors.isDark(context)
                        ? null
                        : [
                            BoxShadow(
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                              color: modeColor.withValues(alpha: 0.25),
                            ),
                          ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: SvgPicture.asset(
                    "assets/icons/play_audio.svg",
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _promptItem.item,
                      style: TextStyle(
                        color: onSurface,
                        fontWeight: FontWeight.w500,
                        fontSize: 34,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _promptItem.language,
                      style: TextStyle(
                        color: muted,
                        fontWeight: FontWeight.w300,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _translationInput,
            focusNode: _inputFocus,
            enabled: !_submitted,
            autofocus: true,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!_submitted) _checkAnswer();
            },
            decoration: InputDecoration(
              hintText: 'Type your answer...',
              hintStyle: TextStyle(
                color: ThemeColors.hint(context),
                fontSize: 18,
                fontStyle: FontStyle.italic,
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: ThemeColors.border(context, 0.45),
                  width: 1.5,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: modeColor, width: 2),
              ),
              suffixIcon: IconButton(
                onPressed: _submitted ? null : _checkAnswer,
                icon: Icon(
                  Icons.arrow_forward_rounded,
                  color: muted,
                  size: 26,
                ),
              ),
            ),
            style: TextStyle(
              color: onSurface,
              fontWeight: FontWeight.w500,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _answerItem.language,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                  color: muted,
                ),
              ),
              if (!_submitted)
                Text(
                  'Use any keyboard',
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeColors.hint(context, 0.45),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (!_submitted)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: widget.onSkip,
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _checkAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: const Text(
                    'Check Answer',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (_isCorrect ? green : red)
                    .withValues(alpha: ThemeColors.isDark(context) ? 0.14 : 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (_isCorrect ? green : red).withValues(alpha: 0.55),
                  width: 1.4,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isCorrect
                        ? 'EXACT MATCH'
                        : 'NOT QUITE — COMPARE YOUR ANSWER',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: _isCorrect ? green : red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isCorrect)
                    Text(
                      _answerItem.item,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: onSurface,
                      ),
                    )
                  else ...[
                    Text(
                      'You typed: $_typedAnswer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Correct: ${_answerItem.item}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: red,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _nextSchedulePreview(correct: _isCorrect),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (!_isCorrect) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => widget.onResult(
                        isCorrect: true,
                        wasOverridden: true,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: onSurface,
                        backgroundColor: ThemeColors.elevated(context),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: ThemeColors.border(context, 0.2),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: const Text(
                        'I Was Right',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => widget.onResult(
                      isCorrect: _isCorrect,
                      wasOverridden: false,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    child: const Text(
                      'Next Term →',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
