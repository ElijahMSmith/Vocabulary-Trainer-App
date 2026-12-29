import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/widgets/overlays/confirmation_dialogue.dart';
import 'package:vocab_trainer_app/widgets/search/display_card.dart';
import 'package:vocab_trainer_app/widgets/search/search_bar.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';

const DB_UPDATE_DELAY_MS = 1000;

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final DBHelper _db = DBHelper();

  Term? _currentTerm;
  int? _selectedSetId;
  UniqueKey _searchKey = UniqueKey();
  Timer? _updateTimer;

  void setTerm(Term selected) {
    setState(() => _currentTerm = selected);
  }

  void deleteTerm() async {
    if (_currentTerm == null) return;
    bool success = await _db.deleteTerm(_currentTerm!);

    if (mounted && success) {
      Toast.success("Successfully deleted.", context);
      Provider.of<TermListModel>(context, listen: false).remove(_currentTerm!);

      setState(() {
        _currentTerm = null;
        _searchKey = UniqueKey();
      });
    } else if (mounted) {
      Toast.error("Deletion failed.", context);
    }
  }

  void resetTermWait() async {
    if (_currentTerm == null) return;
    bool success = await _db.resetWait(_currentTerm!);

    if (mounted && success) {
      Toast.success("Successfully reset.", context);
      setState(() {
        _currentTerm!.scheduleIndex = 0;
      });
      Provider.of<TermListModel>(context, listen: false)
          .updateTerm(_currentTerm!);
    } else if (mounted) {
      Toast.error("Reset failed.", context);
    }
  }

  void updateTermInDB() async {
    _updateTimer?.cancel();
    _updateTimer = Timer(const Duration(milliseconds: DB_UPDATE_DELAY_MS), () {
      if (_currentTerm != null) {
        _db.updateTerm(_currentTerm!);
        if (mounted) {
          Provider.of<TermListModel>(context, listen: false)
              .rebuildLanguageTracker();
        }
      }
    });
  }

  Widget _buildSetFilterRow(TermListModel model) {
    if (model.sets.isEmpty) return const SizedBox.shrink();

    final accent = ThemeColors.accentPurple(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final border = ThemeColors.border(context, 0.16);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(
                  'All (${model.terms.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _selectedSetId == null ? Colors.white : onSurface,
                  ),
                ),
                selected: _selectedSetId == null,
                showCheckmark: false,
                selectedColor: accent,
                backgroundColor: surface,
                side: BorderSide(
                  color: _selectedSetId == null ? accent : border,
                ),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onSelected: (_) {
                  setState(() {
                    _selectedSetId = null;
                    _searchKey = UniqueKey();
                  });
                },
              ),
            ),
            for (final setItem in model.sets)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(
                    '${setItem.name} (${model.getTermCountForSet(setItem.id)})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _selectedSetId == setItem.id
                          ? Colors.white
                          : onSurface,
                    ),
                  ),
                  selected: _selectedSetId == setItem.id,
                  showCheckmark: false,
                  selectedColor: accent,
                  backgroundColor: surface,
                  side: BorderSide(
                    color: _selectedSetId == setItem.id ? accent : border,
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) {
                    setState(() {
                      _selectedSetId = setItem.id;
                      _searchKey = UniqueKey();
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statPill({
    required String label,
    required String value,
    required String subtitle,
    bool accentSub = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: ThemeColors.surface(context),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: ThemeColors.border(context, 0.14)),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              offset: const Offset(0, 2),
              color: ThemeColors.shadow(context, 0.04),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: ThemeColors.muted(context),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value.isEmpty ? "—" : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: ThemeColors.onSurface(context),
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: accentSub ? FontWeight.w600 : FontWeight.w400,
                color: accentSub
                    ? ThemeColors.accentPurple(context)
                    : ThemeColors.muted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purple = ThemeColors.accentPurple(context);
    final red = ThemeColors.accentRed(context);
    final isDark = ThemeColors.isDark(context);

    final ageString = _currentTerm?.ageString ?? "";
    final memoryStatusString =
        _currentTerm?.memoryStatusString ?? "Status: N/A";
    final nextCheckString = _currentTerm?.nextCheckString ?? " N/A";
    final nextParts = nextCheckString.trim().split(' ');
    final nextVal = nextParts.isNotEmpty ? nextParts.first : "N/A";
    final nextSub = _currentTerm == null
        ? "No term selected"
        : "Step ${_currentTerm!.scheduleIndex}";

    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        if (_selectedSetId != null &&
            !termModel.sets.any((s) => s.id == _selectedSetId)) {
          _selectedSetId = null;
        }
        final filteredTerms = _selectedSetId == null
            ? termModel.terms
            : termModel.terms
                .where((t) => t.setIds.contains(_selectedSetId))
                .toList();

        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        "Edit Terms",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: ThemeColors.onSurface(context),
                        ),
                      ),
                      Text(
                        "${termModel.terms.length} terms",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ThemeColors.muted(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TermSearchBar(
                    filteredTerms,
                    onSubmit: setTerm,
                    key: _searchKey,
                  ),
                  _buildSetFilterRow(termModel),
                  const SizedBox(height: 14),
                  DisplayCard(
                    _currentTerm,
                    key: ObjectKey(_currentTerm),
                    afterUpdate: updateTermInDB,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statPill(
                        label: "EXISTED FOR",
                        value: ageString,
                        subtitle: memoryStatusString,
                      ),
                      const SizedBox(width: 9),
                      _statPill(
                        label: "NEXT PRACTICE",
                        value: nextParts.length > 1
                            ? "$nextVal ${nextParts.sublist(1).join(' ')}"
                            : nextVal,
                        subtitle: nextSub,
                        accentSub: _currentTerm != null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _currentTerm == null
                              ? null
                              : () {
                                  ConfirmationDialogue(
                                    bodyText:
                                        "This term will be reset for review after your first scheduled practice duration.",
                                    friendly: true,
                                    onConfirm: resetTermWait,
                                  ).show(context);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                purple.withValues(alpha: 0.35),
                            disabledForegroundColor:
                                Colors.white.withValues(alpha: 0.7),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Reset Schedule",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _currentTerm == null
                              ? null
                              : () {
                                  ConfirmationDialogue(
                                    friendly: false,
                                    onConfirm: deleteTerm,
                                  ).show(context);
                                },
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                red.withValues(alpha: isDark ? 0.14 : 0.09),
                            foregroundColor: red,
                            disabledForegroundColor: red.withValues(alpha: 0.4),
                            side: BorderSide(
                              color: red.withValues(
                                  alpha: _currentTerm == null ? 0.2 : 0.42),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Delete Term",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
