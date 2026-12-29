import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/widgets/overlays/language_selector.dart';

class TermInputCard extends StatefulWidget {
  final void Function(TermWithHint) onDelete;
  final List<TermSet> availableSets;
  final VoidCallback onCreateSet;
  final int index;
  final TermWithHint _data;

  const TermInputCard(
    this._data, {
    super.key,
    required this.onDelete,
    required this.availableSets,
    required this.onCreateSet,
    this.index = 0,
  });

  @override
  State<TermInputCard> createState() => _TermInputCardState();
}

class _TermInputCardState extends State<TermInputCard> {
  final TextEditingController termController = TextEditingController();
  final TextEditingController defController = TextEditingController();

  @override
  void initState() {
    super.initState();
    termController.text = widget._data.term.term.item;
    defController.text = widget._data.term.definition.item;

    termController.addListener(() {
      widget._data.term.term.item = termController.value.text;
    });
    defController.addListener(() {
      widget._data.term.definition.item = defController.value.text;
    });
  }

  @override
  void dispose() {
    termController.dispose();
    defController.dispose();
    super.dispose();
  }

  Widget _buildInputLine({
    required TextEditingController controller,
    required String label,
    required String language,
    required void Function(String) onChangeLanguage,
  }) {
    final data = widget._data;
    final onSurface = ThemeColors.onSurface(context);
    final blue = ThemeColors.accentBlue(context);
    final border = ThemeColors.border(context, 0.14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: ThemeColors.muted(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => LanguageSelector(
                currentSelection: language,
                onLanguageSelect: onChangeLanguage,
              ).show(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      language,
                      style: TextStyle(
                        color: blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down_rounded, size: 16, color: blue),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 9,
            ),
            filled: true,
            fillColor: ThemeColors.inputFill(context),
            hintText: label == "Term" ? data.hint.term : data.hint.definition,
            hintStyle: TextStyle(
              color: ThemeColors.hint(context),
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(
                color: ThemeColors.accentPurple(context),
                width: 1.3,
              ),
            ),
          ),
          style: TextStyle(
            color: onSurface,
            fontWeight: FontWeight.w500,
            fontSize: 14.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSetChips(Term termObj) {
    if (widget.availableSets.isEmpty) return const SizedBox.shrink();

    final blue = ThemeColors.accentBlue(context);
    final accent = ThemeColors.accentPurple(context);
    final isDark = ThemeColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 5,
        runSpacing: 4,
        children: [
          for (final setItem in widget.availableSets)
            FilterChip(
              label: Text(
                setItem.name,
                style: TextStyle(
                  fontSize: 11,
                  color: termObj.setIds.contains(setItem.id)
                      ? blue
                      : ThemeColors.muted(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
              selected: termObj.setIds.contains(setItem.id),
              showCheckmark: false,
              selectedColor: blue.withValues(alpha: isDark ? 0.18 : 0.11),
              backgroundColor: ThemeColors.elevated(context),
              side: BorderSide(
                color: termObj.setIds.contains(setItem.id)
                    ? blue.withValues(alpha: 0.45)
                    : ThemeColors.border(context, 0.14),
                width: 0.9,
              ),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    termObj.setIds.add(setItem.id);
                  } else {
                    termObj.setIds.remove(setItem.id);
                  }
                });
              },
            ),
          ActionChip(
            label: Text(
              '+',
              style: TextStyle(
                fontSize: 12,
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: accent.withValues(alpha: isDark ? 0.14 : 0.08),
            side: BorderSide(
              color: accent.withValues(alpha: 0.45),
              width: 0.9,
            ),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            onPressed: widget.onCreateSet,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final termObj = widget._data.term;
    final red = ThemeColors.accentRed(context);
    final isDark = ThemeColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ThemeColors.border(context, 0.14)),
        color: ThemeColors.surface(context),
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            offset: const Offset(0, 2),
            color: ThemeColors.shadow(context, 0.04),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TERM ${widget.index + 1}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: ThemeColors.muted(context),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => widget.onDelete(widget._data),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: red.withValues(alpha: isDark ? 0.16 : 0.10),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.close_rounded, size: 15, color: red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildInputLine(
            controller: termController,
            label: "Term",
            language: termObj.term.language,
            onChangeLanguage: (newLanguage) {
              setState(() => termObj.term.language = newLanguage);
            },
          ),
          const SizedBox(height: 8),
          _buildInputLine(
            controller: defController,
            label: "Definition",
            language: termObj.definition.language,
            onChangeLanguage: (newLanguage) {
              setState(() => termObj.definition.language = newLanguage);
            },
          ),
          _buildSetChips(termObj),
        ],
      ),
    );
  }
}
