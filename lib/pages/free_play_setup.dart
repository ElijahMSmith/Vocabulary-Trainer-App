import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/review.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';

class FreePlaySetupPage extends StatefulWidget {
  const FreePlaySetupPage({super.key});

  @override
  State<FreePlaySetupPage> createState() => _FreePlaySetupPageState();
}

class _FreePlaySetupPageState extends State<FreePlaySetupPage> {
  final Set<int> _selectedSetIds = {};
  final TextEditingController _countController =
      TextEditingController(text: '20');
  PromptDirection _direction = PromptDirection.termToDef;
  bool _affectSchedule = false;
  bool _initializedSelection = false;

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  List<Term> _poolFor(TermListModel model) {
    if (model.sets.isEmpty) return List<Term>.from(model.terms);
    return model.getTermsForSets(_selectedSetIds);
  }

  Widget _buildDirectionSegment(String label, PromptDirection value) {
    final selected = _direction == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _direction = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? ThemeColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected
                ? [
                    BoxShadow(
                      blurRadius: 3,
                      color: Colors.black.withValues(alpha: 0.08),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? ThemeColors.secondary
                  : ThemeColors.black.withValues(alpha: 0.65),
            ),
          ),
        ),
      ),
    );
  }

  void _startSession(List<Term> pool) {
    if (pool.isEmpty) return;
    final shuffled = List<Term>.from(pool)..shuffle();
    final parsed = int.tryParse(_countController.text) ?? shuffled.length;
    final count = parsed.clamp(1, shuffled.length);

    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Review(
          shuffled.take(count).toList(),
          mode: ReviewMode.freePlay,
          direction: _direction,
          affectSchedule: _affectSchedule,
          skipReadyCheck: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: ThemeColors.secondary.withValues(alpha: 0.6),
        width: 0.8,
      ),
      borderRadius: BorderRadius.circular(12),
    );

    return Consumer<TermListModel>(
      builder: (context, model, child) {
        if (!_initializedSelection && model.sets.isNotEmpty) {
          _initializedSelection = true;
          _selectedSetIds.addAll(model.sets.map((s) => s.id));
        } else {
          _selectedSetIds.removeWhere(
            (id) => !model.sets.any((s) => s.id == id),
          );
        }

        final pool = _poolFor(model);
        final poolSize = pool.length;
        final allSelected = model.sets.isNotEmpty &&
            _selectedSetIds.length == model.sets.length;
        final parsedCount = int.tryParse(_countController.text) ?? poolSize;
        final effectiveCount =
            poolSize == 0 ? 0 : parsedCount.clamp(1, poolSize);

        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          appBar: ThemedAppBar('Free Play'),
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (model.sets.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SELECT ONE OR MORE SETS',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: ThemeColors.black.withValues(alpha: 0.6),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            if (allSelected) {
                              _selectedSetIds.clear();
                            } else {
                              _selectedSetIds
                                  .addAll(model.sets.map((s) => s.id));
                            }
                          });
                        },
                        child: Text(
                          allSelected ? 'Clear All' : 'Select All',
                          style: const TextStyle(
                            color: ThemeColors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: model.sets.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final setItem = model.sets[index];
                        final selected = _selectedSetIds.contains(setItem.id);
                        final count = model.getTermCountForSet(setItem.id);
                        final langs = model.getLanguagesForSet(setItem.id);

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedSetIds.remove(setItem.id);
                              } else {
                                _selectedSetIds.add(setItem.id);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? ThemeColors.secondary
                                      .withValues(alpha: 0.06)
                                  : ThemeColors.primary,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? ThemeColors.secondary
                                    : ThemeColors.black.withValues(alpha: 0.14),
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  color: selected
                                      ? ThemeColors.secondary
                                      : ThemeColors.black
                                          .withValues(alpha: 0.35),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        setItem.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: ThemeColors.black,
                                        ),
                                      ),
                                      if (langs.isNotEmpty)
                                        Text(
                                          langs.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: ThemeColors.black
                                                .withValues(alpha: 0.55),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$count',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? ThemeColors.secondary
                                        : ThemeColors.black
                                            .withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: Center(
                      child: Text(
                        'No sets created yet.\nFree Play will shuffle from all ${model.terms.length} saved terms.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: ThemeColors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ThemeColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ThemeColors.black.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Selected pool',
                            style: TextStyle(
                              fontSize: 14,
                              color: ThemeColors.black.withValues(alpha: 0.65),
                            ),
                          ),
                          Text(
                            '$poolSize ${poolSize == 1 ? "term" : "terms"} available',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ThemeColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'How many terms?',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            height: 38,
                            child: TextField(
                              controller: _countController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              onTapOutside: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: ThemeColors.accent,
                                enabledBorder: inputBorder,
                                focusedBorder: inputBorder,
                                contentPadding: const EdgeInsets.all(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'DIRECTION',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: ThemeColors.black.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: ThemeColors.black.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Row(
                          children: [
                            _buildDirectionSegment(
                              'Term → Def',
                              PromptDirection.termToDef,
                            ),
                            _buildDirectionSegment(
                              'Def → Term',
                              PromptDirection.defToTerm,
                            ),
                            _buildDirectionSegment(
                              'Mixed',
                              PromptDirection.mixed,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Affects review schedule',
                            style: TextStyle(fontSize: 14),
                          ),
                          Switch(
                            value: _affectSchedule,
                            activeThumbColor: ThemeColors.secondary,
                            onChanged: (val) =>
                                setState(() => _affectSchedule = val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed:
                      poolSize == 0 ? null : () => _startSession(pool),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeColors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: Text(
                    poolSize == 0
                        ? 'Select a Set to Start'
                        : 'Start Free Play ($effectiveCount ${effectiveCount == 1 ? "Term" : "Terms"})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }
}
