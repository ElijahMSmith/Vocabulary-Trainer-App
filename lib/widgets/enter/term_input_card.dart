import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/widgets/overlays/language_selector.dart';

class TermInputCard extends StatefulWidget {
  final void Function(TermWithHint) onDelete;
  final List<TermSet> availableSets;
  final VoidCallback onCreateSet;
  final TermWithHint _data;

  const TermInputCard(
    this._data, {
    super.key,
    required this.onDelete,
    required this.availableSets,
    required this.onCreateSet,
  });

  @override
  State<TermInputCard> createState() => _TermInputCardState();
}

class _TermInputCardState extends State<TermInputCard> {
  TextEditingController termController = TextEditingController();
  TextEditingController defController = TextEditingController();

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

  Widget buildInputLine({
    required TextEditingController controller,
    required String label,
    required String language,
    required void Function(String) onChangeLanguage,
  }) {
    TermWithHint data = widget._data;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 2.5),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: label == "Term" ? data.hint.term : data.hint.definition,
              hintStyle: TextStyle(
                  color: ThemeColors.black.withValues(alpha: .4),
                  fontSize: 18,
                  fontStyle: FontStyle.italic),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: ThemeColors.black),
              ),
            ),
            style: const TextStyle(
                color: ThemeColors.black,
                fontWeight: FontWeight.w500,
                fontSize: 18),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                  color: ThemeColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w300),
            ),
            InkWell(
              onTap: () => LanguageSelector(
                currentSelection: language,
                onLanguageSelect: onChangeLanguage,
              ).show(context),
              child: Text(
                language,
                style: const TextStyle(
                    color: ThemeColors.blue, fontWeight: FontWeight.w500),
              ),
            )
          ],
        )
      ],
    );
  }

  Widget buildSetChips(Term termObj) {
    if (widget.availableSets.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final setItem in widget.availableSets)
            FilterChip(
              label: Text(
                setItem.name,
                style: TextStyle(
                  fontSize: 11,
                  color: termObj.setIds.contains(setItem.id)
                      ? Colors.white
                      : ThemeColors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
              selected: termObj.setIds.contains(setItem.id),
              showCheckmark: false,
              selectedColor: ThemeColors.blue,
              backgroundColor: ThemeColors.blue.withValues(alpha: 0.08),
              side: BorderSide(
                color: ThemeColors.blue.withValues(alpha: 0.35),
                width: 0.8,
              ),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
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
            label: const Text(
              '+',
              style: TextStyle(
                fontSize: 12,
                color: ThemeColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: ThemeColors.secondary.withValues(alpha: 0.06),
            side: BorderSide(
              color: ThemeColors.secondary.withValues(alpha: 0.4),
              width: 0.8,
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
    Term termObj = widget._data.term;
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ThemeColors.black.withValues(alpha: .2),
          width: .5,
          strokeAlign: BorderSide.strokeAlignCenter,
        ),
        color: ThemeColors.primary,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 25, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildInputLine(
                    controller: termController,
                    label: "Term",
                    language: termObj.term.language,
                    onChangeLanguage: (newLanguage) {
                      setState(() {
                        termObj.term.language = newLanguage;
                      });
                    },
                  ),
                  buildInputLine(
                    controller: defController,
                    label: "Definition",
                    language: termObj.definition.language,
                    onChangeLanguage: (newLanguage) {
                      setState(() {
                        termObj.definition.language = newLanguage;
                      });
                    },
                  ),
                  buildSetChips(termObj),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: ThemeColors.red, width: 1),
              shape: BoxShape.circle,
            ),
            margin: const EdgeInsets.only(left: 16, right: 20),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(25),
              ),
              child: Material(
                child: IconButton(
                  onPressed: () => widget.onDelete(widget._data),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 30,
                    color: ThemeColors.red,
                  ),
                  color: ThemeColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
