import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/widgets/overlays/create_set_dialog.dart';
import 'package:vocab_trainer_app/widgets/overlays/language_selector.dart';

class DisplayCard extends StatefulWidget {
  final Term? _data;
  final void Function() afterUpdate;

  const DisplayCard(this._data, {super.key, required this.afterUpdate});

  @override
  State<DisplayCard> createState() => _DisplayCardState();
}

class _DisplayCardState extends State<DisplayCard> {
  TextEditingController termController = TextEditingController();
  TextEditingController defController = TextEditingController();
  int lastTermId = -1;

  Timer? updateDelay;
  bool lastSaveSuccess = true;

  String getStatusText() {
    return widget._data == null
        ? "Nothing Selected"
        : (updateDelay != null && updateDelay!.isActive
            ? "Saving..."
            : "Saved!");
  }

  void resetTimer() {
    if (updateDelay != null) updateDelay!.cancel();

    setState(() {
      updateDelay = Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          updateDelay = null;
        });
        widget.afterUpdate();
      });
    });
  }

  @override
  void initState() {
    super.initState();
    termController.text = widget._data?.term.item ?? "";
    defController.text = widget._data?.definition.item ?? "";
    lastTermId = widget._data?.id ?? -1;

    termController.addListener(() {
      widget._data?.term.item = termController.value.text;
      resetTimer();
    });

    defController.addListener(() {
      widget._data?.definition.item = defController.value.text;
      resetTimer();
    });
  }

  @override
  void dispose() {
    updateDelay?.cancel();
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
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 2.5),
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: ThemeColors.black),
              ),
            ),
            style: const TextStyle(
              color: ThemeColors.black,
              fontWeight: FontWeight.w400,
              fontSize: 24,
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: ThemeColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w300,
              ),
            ),
            InkWell(
              onTap: language == "Not Selected"
                  ? null
                  : () {
                      LanguageSelector(
                        currentSelection: language,
                        onLanguageSelect: onChangeLanguage,
                      ).show(context);
                    },
              child: Text(
                language,
                style: TextStyle(
                  color: ThemeColors.blue.withValues(
                      alpha: language == "Not Selected" ? .4 : 1),
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showAddSetMenu(Term term, TermListModel model) async {
    final available =
        model.sets.where((s) => !term.setIds.contains(s.id)).toList();

    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: ThemeColors.accent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add to Set',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                for (final setItem in available)
                  ListTile(
                    title: Text(setItem.name),
                    leading: const Icon(Icons.label_outline,
                        color: ThemeColors.secondary),
                    onTap: () => Navigator.pop(sheetContext, setItem.id),
                  ),
                ListTile(
                  title: const Text(
                    'Create New Set...',
                    style: TextStyle(
                      color: ThemeColors.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  leading: const Icon(Icons.add_rounded,
                      color: ThemeColors.secondary),
                  onTap: () => Navigator.pop(sheetContext, -1),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null || !mounted) return;
    if (choice == -1) {
      final name = await showSetNameDialog(context);
      if (name == null || !mounted) return;
      final created = await model.createSet(name);
      final updated = Set<int>.from(term.setIds)..add(created.id);
      await model.updateTermSets(term, updated);
    } else {
      final updated = Set<int>.from(term.setIds)..add(choice);
      await model.updateTermSets(term, updated);
    }
  }

  Widget _buildSetRow(Term data) {
    return Consumer<TermListModel>(
      builder: (context, model, child) {
        final assigned = model.sets
            .where((s) => data.setIds.contains(s.id))
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SETS',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: ThemeColors.black.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final setItem in assigned)
                    InputChip(
                      label: Text(
                        setItem.name,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ThemeColors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      deleteIconColor: ThemeColors.blue,
                      backgroundColor:
                          ThemeColors.blue.withValues(alpha: 0.08),
                      side: BorderSide(
                        color: ThemeColors.blue.withValues(alpha: 0.35),
                      ),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onDeleted: () async {
                        final updated = Set<int>.from(data.setIds)
                          ..remove(setItem.id);
                        await model.updateTermSets(data, updated);
                      },
                    ),
                  ActionChip(
                    label: const Text(
                      '+ Add Set',
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeColors.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor:
                        ThemeColors.secondary.withValues(alpha: 0.06),
                    side: BorderSide(
                      color: ThemeColors.secondary.withValues(alpha: 0.45),
                    ),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onPressed: () => _showAddSetMenu(data, model),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Term? data = widget._data;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ThemeColors.black.withValues(alpha: .2),
          width: .5,
          strokeAlign: BorderSide.strokeAlignCenter,
        ),
        color: ThemeColors.primary,
      ),
      padding: const EdgeInsets.only(bottom: 10, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildInputLine(
            controller: termController,
            label: "Term",
            language: data?.term.language ?? "Not Selected",
            onChangeLanguage: (newLanguage) {
              if (data != null) {
                setState(() {
                  data.term.language = newLanguage;
                });
                resetTimer();
              }
            },
          ),
          buildInputLine(
            controller: defController,
            label: "Definition",
            language: data?.definition.language ?? "Not Selected",
            onChangeLanguage: (newLanguage) {
              if (data != null) {
                setState(() {
                  data.definition.language = newLanguage;
                });
                resetTimer();
              }
            },
          ),
          if (data != null) _buildSetRow(data),
          const SizedBox(height: 15),
          Text(
            getStatusText(),
            style: TextStyle(
              color: ThemeColors.secondary.withValues(alpha: .4),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}
