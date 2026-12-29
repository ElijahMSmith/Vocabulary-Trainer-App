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
  final TextEditingController termController = TextEditingController();
  final TextEditingController defController = TextEditingController();
  int lastTermId = -1;

  Timer? updateDelay;

  String getStatusText() {
    return widget._data == null
        ? "Nothing Selected"
        : (updateDelay != null && updateDelay!.isActive
            ? "Saving..."
            : "Saved");
  }

  void resetTimer() {
    if (updateDelay != null) updateDelay!.cancel();

    setState(() {
      updateDelay = Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() => updateDelay = null);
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

  Widget _buildInputLine({
    required TextEditingController controller,
    required String label,
    required String language,
    required void Function(String) onChangeLanguage,
  }) {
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
              onTap: language == "Not Selected"
                  ? null
                  : () {
                      LanguageSelector(
                        currentSelection: language,
                        onLanguageSelect: onChangeLanguage,
                      ).show(context);
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      language,
                      style: TextStyle(
                        color: blue.withValues(
                            alpha: language == "Not Selected" ? .4 : 1),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    if (language != "Not Selected")
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 16,
                        color: blue,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        TextField(
          controller: controller,
          enabled: widget._data != null,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 10,
            ),
            filled: true,
            fillColor: ThemeColors.inputFill(context),
            hintText: widget._data == null ? "Select a term above…" : null,
            hintStyle: TextStyle(
              color: ThemeColors.hint(context),
              fontSize: 14.5,
              fontStyle: FontStyle.italic,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: ThemeColors.accentPurple(context),
                width: 1.4,
              ),
            ),
          ),
          style: TextStyle(
            color: onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Future<void> _showAddSetMenu(Term term, TermListModel model) async {
    final available =
        model.sets.where((s) => !term.setIds.contains(s.id)).toList();

    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: ThemeColors.elevated(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final accent = ThemeColors.accentPurple(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add to Set',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: ThemeColors.onSurface(sheetContext),
                  ),
                ),
                const SizedBox(height: 10),
                for (final setItem in available)
                  ListTile(
                    title: Text(
                      setItem.name,
                      style: TextStyle(
                        color: ThemeColors.onSurface(sheetContext),
                      ),
                    ),
                    leading: Icon(Icons.label_outline, color: accent),
                    onTap: () => Navigator.pop(sheetContext, setItem.id),
                  ),
                ListTile(
                  title: Text(
                    'Create New Set...',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  leading: Icon(Icons.add_rounded, color: accent),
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
        final blue = ThemeColors.accentBlue(context);
        final accent = ThemeColors.accentPurple(context);
        final isDark = ThemeColors.isDark(context);
        final assigned = model.sets
            .where((s) => data.setIds.contains(s.id))
            .toList();
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final setItem in assigned)
                InputChip(
                  label: Text(
                    setItem.name,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  deleteIconColor: blue,
                  backgroundColor: blue.withValues(alpha: isDark ? 0.16 : 0.10),
                  side: BorderSide(color: blue.withValues(alpha: 0.4)),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onDeleted: () async {
                    final updated = Set<int>.from(data.setIds)
                      ..remove(setItem.id);
                    await model.updateTermSets(data, updated);
                  },
                ),
              ActionChip(
                label: Text(
                  '+ Add Set',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: accent.withValues(alpha: isDark ? 0.14 : 0.08),
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onPressed: () => _showAddSetMenu(data, model),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget._data;
    final green = ThemeColors.accentGreen(context);
    final isSaving = updateDelay != null && updateDelay!.isActive;
    final statusColor = data == null
        ? ThemeColors.hint(context)
        : (isSaving ? ThemeColors.accentPurple(context) : green);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ThemeColors.border(context, 0.14)),
        color: ThemeColors.surface(context),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            offset: const Offset(0, 2),
            color: ThemeColors.shadow(context, 0.04),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInputLine(
            controller: termController,
            label: "Term",
            language: data?.term.language ?? "Not Selected",
            onChangeLanguage: (newLanguage) {
              if (data != null) {
                setState(() => data.term.language = newLanguage);
                resetTimer();
              }
            },
          ),
          const SizedBox(height: 11),
          _buildInputLine(
            controller: defController,
            label: "Definition",
            language: data?.definition.language ?? "Not Selected",
            onChangeLanguage: (newLanguage) {
              if (data != null) {
                setState(() => data.definition.language = newLanguage);
                resetTimer();
              }
            },
          ),
          if (data != null) _buildSetRow(data),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    getStatusText(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (data != null)
                Text(
                  'Auto-saves as you type',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: ThemeColors.muted(context),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
