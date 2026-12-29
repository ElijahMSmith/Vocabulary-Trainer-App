import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/models/term_set.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';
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
    final border = ThemeColors.border(context);

    return Consumer<TermListModel>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          appBar: ThemedAppBar(
            'Manage Sets',
            actionButton: IconButton(
              icon: Icon(
                Icons.add_rounded,
                color: accent,
                size: 30,
              ),
              onPressed: () => _createSet(context, model),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (model.sets.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          'No sets yet.\nCreate one to group and mix words in Free Play.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: muted),
                        ),
                      ),
                    )
                  else ...[
                    Expanded(
                      child: ListView.separated(
                        itemCount: model.sets.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final setItem = model.sets[index];
                          final count = model.getTermCountForSet(setItem.id);
                          final due = model.getDueCountForSet(setItem.id);
                          final langCount =
                              model.getLanguagesForSet(setItem.id).length;
                          final termWord = count == 1 ? 'term' : 'terms';
                          final langWord =
                              langCount == 1 ? 'language' : 'languages';

                          return Container(
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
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
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          color: fg,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$count $termWord · $due due'
                                        '${langCount > 0 ? ' · $langCount $langWord' : ''}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    color: muted,
                                  ),
                                  onPressed: () =>
                                      _renameSet(context, model, setItem),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: ThemeColors.red,
                                  ),
                                  onPressed: () =>
                                      _confirmDeleteSet(context, model, setItem),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Deleting a set removes the tag only — your terms stay safely saved in your library.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    onPressed: () => _createSet(context, model),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Create New Set',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
