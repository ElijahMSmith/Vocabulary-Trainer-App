import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';
import 'package:vocab_trainer_app/widgets/overlays/confirmation_dialogue.dart';
import 'package:vocab_trainer_app/widgets/overlays/create_set_dialog.dart';

class ManageSetsPage extends StatelessWidget {
  const ManageSetsPage({super.key});

  Future<void> _createSet(BuildContext context, TermListModel model) async {
    final name = await showSetNameDialog(context);
    if (name == null || !context.mounted) return;
    await model.createSet(name);
    if (context.mounted) Toast.success('Created "$name"', context);
  }

  Future<void> _renameSet(
    BuildContext context,
    TermListModel model,
    TermSet setItem,
  ) async {
    final newName = await showSetNameDialog(
      context,
      title: 'Rename Set',
      confirmLabel: 'Save',
      initialValue: setItem.name,
    );
    if (newName == null || newName == setItem.name || !context.mounted) return;
    final ok = await model.renameSet(setItem.id, newName);
    if (!context.mounted) return;
    if (ok) {
      Toast.success('Renamed to "$newName"', context);
    } else {
      Toast.error('A set with that name already exists', context);
    }
  }

  void _confirmDeleteSet(
    BuildContext context,
    TermListModel model,
    TermSet setItem,
  ) {
    ConfirmationDialogue(
      bodyText:
          'Delete "${setItem.name}"? Your saved terms will stay in your library.',
      friendly: false,
      onConfirm: () async {
        final ok = await model.deleteSet(setItem.id);
        if (!context.mounted) return;
        if (ok) {
          Toast.success('Deleted "${setItem.name}"', context);
        } else {
          Toast.error('Deletion Failed', context);
        }
      },
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeColors.accentPurple(context);
    final surface = ThemeColors.surface(context);
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);
    final red = ThemeColors.accentRed(context);
    final isDark = ThemeColors.isDark(context);

    return Consumer<TermListModel>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => Navigator.pop(context),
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
                            color: fg,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Manage Sets',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: fg,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _createSet(context, model),
                        style: TextButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text(
                          '+ New',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (model.sets.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          'No sets yet.\nCreate one to group and mix words in Free Play.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: muted),
                        ),
                      ),
                    )
                  else ...[
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: border),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                    color: ThemeColors.shadow(context, 0.04),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  for (int i = 0; i < model.sets.length; i++) ...[
                                    Builder(
                                      builder: (context) {
                                        final setItem = model.sets[i];
                                        final count = model
                                            .getTermCountForSet(setItem.id);
                                        final due = model
                                            .getDueCountForSet(setItem.id);
                                        final langCount = model
                                            .getLanguagesForSet(setItem.id)
                                            .length;
                                        final termWord =
                                            count == 1 ? 'term' : 'terms';
                                        final langWord = langCount == 1
                                            ? 'language'
                                            : 'languages';
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      setItem.name,
                                                      style: TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: fg,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '$count $termWord · $due due'
                                                      '${langCount > 0 ? ' · $langCount $langWord' : ''}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: muted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                                onTap: () => _renameSet(
                                                  context,
                                                  model,
                                                  setItem,
                                                ),
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration: BoxDecoration(
                                                    color: ThemeColors.elevated(
                                                        context),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            9),
                                                    border: Border.all(
                                                        color: border),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Icon(
                                                    Icons.edit_outlined,
                                                    color: muted,
                                                    size: 16,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 7),
                                              InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                                onTap: () => _confirmDeleteSet(
                                                  context,
                                                  model,
                                                  setItem,
                                                ),
                                                child: Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration: BoxDecoration(
                                                    color: red.withValues(
                                                      alpha:
                                                          isDark ? 0.16 : 0.10,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            9),
                                                    border: Border.all(
                                                      color: red.withValues(
                                                          alpha: 0.35),
                                                    ),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Icon(
                                                    Icons.close_rounded,
                                                    color: red,
                                                    size: 17,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    if (i < model.sets.length - 1)
                                      Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: border,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Deleting a set removes the tag only — your saved terms stay safely in your library.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: () => _createSet(context, model),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'Create New Set',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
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
