import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/util.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';

class ReadyCheck extends StatefulWidget {
  final List<Term> availableTerms;
  final void Function(List<Term> selectedTerms, PromptDirection direction)
      onStart;

  const ReadyCheck({
    super.key,
    required this.availableTerms,
    required this.onStart,
  });

  @override
  State<ReadyCheck> createState() => _ReadyCheckState();
}

class _ReadyCheckState extends State<ReadyCheck> {
  final TextEditingController _controller = TextEditingController();
  final Set<int> _selectedSetIds = {};
  PromptDirection _direction = PromptDirection.termToDef;

  List<Term> get _filteredTerms {
    if (_selectedSetIds.isEmpty) return widget.availableTerms;
    return widget.availableTerms
        .where((t) => t.setIds.any(_selectedSetIds.contains))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _controller.text = widget.availableTerms.length.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncCountWithFiltered() {
    final maxCount = _filteredTerms.length;
    final parsed = int.tryParse(_controller.text) ?? maxCount;
    final clamped = maxCount == 0 ? 0 : parsed.clamp(1, maxCount);
    _controller.text = clamped.toString();
  }

  Widget _buildDirectionSegment(String label, PromptDirection value) {
    final selected = _direction == value;
    final isDark = ThemeColors.isDark(context);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _direction = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? ThemeColors.elevated(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected && !isDark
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
                  ? ThemeColors.accentPurple(context)
                  : ThemeColors.muted(context, 0.65),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeColors.isDark(context);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final surface = ThemeColors.surface(context);
    final onSurface = ThemeColors.onSurface(context);
    final border = ThemeColors.border(context, 0.14);

    final inputBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: accent.withValues(alpha: .7),
        width: 0.9,
        strokeAlign: BorderSide.strokeAlignCenter,
      ),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    );

    final filtered = _filteredTerms;
    final availableCount = filtered.length;

    return Consumer<TermListModel>(
      builder: (context, model, child) {
        final setsWithDue = model.sets
            .map(
              (s) => (
                set: s,
                due: widget.availableTerms
                    .where((t) => t.setIds.contains(s.id))
                    .length,
              ),
            )
            .where((entry) => entry.due > 0)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "You have $availableCount\n${makePluralIfNeeded("term", availableCount)} to review.",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w600,
                  height: 1.12,
                  color: onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                "Due today on your spaced-repetition schedule",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: ThemeColors.muted(context),
                ),
              ),
              if (setsWithDue.isNotEmpty) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FILTER DUE TERMS BY SET',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: ThemeColors.muted(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: Text(
                              'All Due (${widget.availableTerms.length})',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: _selectedSetIds.isEmpty
                                    ? Colors.white
                                    : onSurface,
                              ),
                            ),
                            selected: _selectedSetIds.isEmpty,
                            showCheckmark: false,
                            selectedColor: accent,
                            backgroundColor: ThemeColors.elevated(context),
                            side: BorderSide(
                              color: _selectedSetIds.isEmpty
                                  ? accent
                                  : ThemeColors.border(context, 0.2),
                            ),
                            onSelected: (_) {
                              setState(() {
                                _selectedSetIds.clear();
                                _syncCountWithFiltered();
                              });
                            },
                          ),
                          for (final entry in setsWithDue)
                            FilterChip(
                              label: Text(
                                '${entry.set.name} (${entry.due})',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: _selectedSetIds.contains(entry.set.id)
                                      ? Colors.white
                                      : onSurface,
                                ),
                              ),
                              selected: _selectedSetIds.contains(entry.set.id),
                              showCheckmark: false,
                              selectedColor: accent,
                              backgroundColor: ThemeColors.elevated(context),
                              side: BorderSide(
                                color: _selectedSetIds.contains(entry.set.id)
                                    ? accent
                                    : ThemeColors.border(context, 0.2),
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedSetIds.add(entry.set.id);
                                  } else {
                                    _selectedSetIds.remove(entry.set.id);
                                  }
                                  _syncCountWithFiltered();
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "I want to review",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: onSurface,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: SizedBox(
                      width: 56,
                      height: 40,
                      child: TextField(
                        controller: _controller,
                        keyboardType: TextInputType.number,
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                          color: onSurface,
                        ),
                        textAlign: TextAlign.center,
                        textAlignVertical: TextAlignVertical.center,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: ThemeColors.inputFill(context),
                          enabledBorder: inputBorder,
                          focusedBorder: inputBorder,
                          contentPadding: const EdgeInsets.all(5),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    "term(s)",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'PROMPT DIRECTION',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: ThemeColors.muted(context),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeColors.darkInput
                      : ThemeColors.black.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(11),
                  border: isDark ? Border.all(color: border) : null,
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
                    _buildDirectionSegment('Mixed', PromptDirection.mixed),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Center(
                child: ElevatedButton(
                  onPressed: availableCount == 0
                      ? null
                      : () {
                          final pool = List<Term>.from(filtered)..shuffle();
                          final parsed =
                              int.tryParse(_controller.text) ?? pool.length;
                          final count = parsed.clamp(1, pool.length);
                          widget.onStart(
                            pool.take(count).toList(),
                            _direction,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 34,
                    ),
                  ),
                  child: const Text(
                    "Let's Go!",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
