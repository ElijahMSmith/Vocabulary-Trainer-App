import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/util.dart';
import 'package:vocab_trainer_app/models/review_options.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';

class ReadyCheck extends StatefulWidget {
  final List<Term> availableTerms;
  final VoidCallback onBack;
  final void Function(List<Term> selectedTerms, PromptDirection direction)
      onStart;

  const ReadyCheck({
    super.key,
    required this.availableTerms,
    required this.onBack,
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

  void _start(List<Term> filtered) {
    if (filtered.isEmpty) return;
    final pool = List<Term>.from(filtered)..shuffle();
    final parsed = int.tryParse(_controller.text) ?? pool.length;
    final count = parsed.clamp(1, pool.length);
    widget.onStart(pool.take(count).toList(), _direction);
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
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);

    final inputBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: accent.withValues(alpha: .7),
        width: 0.9,
        strokeAlign: BorderSide.strokeAlignCenter,
      ),
      borderRadius: const BorderRadius.all(Radius.circular(10)),
    );

    final filtered = _filteredTerms;
    final availableCount = filtered.length;
    final canStart = availableCount > 0;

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

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: widget.onBack,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: border),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.chevron_left_rounded,
                          color: onSurface,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Practice',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: onSurface,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: canStart ? () => _start(filtered) : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: canStart
                              ? blue
                              : ThemeColors.border(context, 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Start',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: canStart
                                ? Colors.white
                                : ThemeColors.hint(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$availableCount ${makePluralIfNeeded("Term", availableCount)} Due',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: onSurface,
                                          ),
                                        ),
                                        Text(
                                          'Choose how many to practice now',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: 58,
                                    height: 36,
                                    child: TextField(
                                      controller: _controller,
                                      keyboardType: TextInputType.number,
                                      onTapOutside: (_) => FocusManager
                                          .instance.primaryFocus
                                          ?.unfocus(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: onSurface,
                                      ),
                                      textAlign: TextAlign.center,
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor:
                                            ThemeColors.inputFill(context),
                                        enabledBorder: inputBorder,
                                        focusedBorder: inputBorder,
                                        contentPadding:
                                            const EdgeInsets.all(4),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Divider(height: 24, color: border),
                              Text(
                                'PROMPT DIRECTION',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? ThemeColors.darkInput
                                      : ThemeColors.black
                                          .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(11),
                                  border: isDark
                                      ? Border.all(color: border)
                                      : null,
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
                            ],
                          ),
                        ),
                        if (setsWithDue.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.only(left: 2, bottom: 8),
                            child: Text(
                              'FILTER BY SET (OPTIONAL)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: muted,
                              ),
                            ),
                          ),
                          for (final entry in setsWithDue) ...[
                            Builder(
                              builder: (context) {
                                final selected =
                                    _selectedSetIds.contains(entry.set.id);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      setState(() {
                                        if (selected) {
                                          _selectedSetIds.remove(entry.set.id);
                                        } else {
                                          _selectedSetIds.add(entry.set.id);
                                        }
                                        _syncCountWithFiltered();
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? accent.withValues(
                                                alpha: isDark ? 0.16 : 0.08,
                                              )
                                            : surface,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: selected ? accent : border,
                                          width: selected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            selected
                                                ? Icons.check_box_rounded
                                                : Icons
                                                    .check_box_outline_blank_rounded,
                                            color: selected
                                                ? accent
                                                : ThemeColors.hint(
                                                    context, 0.35),
                                            size: 22,
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Text(
                                              entry.set.name,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: onSurface,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '${entry.due} due',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: selected ? accent : muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
