import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/manage_sets.dart';
import 'package:vocab_trainer_app/pages/notifications.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';
import 'package:vocab_trainer_app/widgets/overlays/confirmation_dialogue.dart';
import 'package:vocab_trainer_app/widgets/overlays/schedule_editor_dialog.dart';
import 'package:vocab_trainer_app/widgets/settings/settings_button.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  SPHelper sp = SPHelper();
  DBHelper db = DBHelper();

  Future<void> _editSchedule() async {
    final updated = await showScheduleEditorDialog(
      context,
      initialSchedule: sp.schedule,
    );
    if (updated == null || !mounted) return;
    final success = await sp.updateSchedule(updated);
    if (!mounted) return;
    if (success) {
      Toast.success('Updated Practice Schedule', context);
      setState(() {});
    } else {
      Toast.error('Failed to Save Schedule', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        return Scaffold(
          appBar: ThemedAppBar("Settings"),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SettingsButton(
                    text: "Modify Practice Schedule",
                    onPress: _editSchedule,
                  ),
                  SettingsButton(
                    text: "Manage Sets / Tags",
                    onPress: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const ManageSetsPage(),
                        ),
                      );
                    },
                  ),
                  SettingsButton(
                    text: "Manage Notifications",
                    onPress: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const NotificationsPage(),
                        ),
                      );
                    },
                  ),
                  SettingsButton(
                    text: "Reset Schedule After Miss",
                    isSwitch: true,
                    initialSwitchToggleState: sp.resetAfterMiss,
                    onSwitchChange: (newVal) => sp.updateResetAfterMiss(newVal),
                  ),
                  SettingsButton(
                    text: "Case-Sensitive Grading",
                    isSwitch: true,
                    initialSwitchToggleState: sp.caseSensitiveGrading,
                    onSwitchChange: (newVal) =>
                        sp.updateCaseSensitiveGrading(newVal),
                  ),
                  SettingsButton(
                    text: "Dark Theme",
                    isSwitch: true,
                    initialSwitchToggleState: termModel.useDarkTheme,
                    onSwitchChange: (newVal) {
                      sp.updateUseDarkTheme(newVal);
                      termModel.setDarkTheme(newVal);
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Danger Zone",
                    style: TextStyle(
                      color: ThemeColors.red,
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SettingsButton(
                    text: "Reset All Term Schedules",
                    dangerous: true,
                    onPress: () {
                      ConfirmationDialogue(
                        bodyText:
                            "You must confirm this reset. This action is irreversible!",
                        friendly: false,
                        hasWrittenConfirmation: true,
                        onConfirm: () async {
                          bool success = await db.resetAllWaits();
                          if (!context.mounted) return;
                          if (success) {
                            Toast.success("Successfully Reset", context);
                            termModel.resetTermWaits();
                          } else {
                            Toast.error("Reset Failed", context);
                          }
                        },
                      ).show(context);
                    },
                  ),
                  SettingsButton(
                    text: "Delete All Terms",
                    dangerous: true,
                    onPress: () {
                      ConfirmationDialogue(
                        bodyText:
                            "You must confirm this deletion. This action is irreversible!",
                        friendly: false,
                        hasWrittenConfirmation: true,
                        onConfirm: () async {
                          bool success = await db.deleteAllTerms();
                          if (!context.mounted) return;
                          if (success) {
                            Toast.success("Successfully Deleted", context);
                            termModel.clear();
                          } else {
                            Toast.error("Deletion Failed", context);
                          }
                        },
                      ).show(context);
                    },
                  ),
                ],
              ),
            ),
          ),
          backgroundColor: ThemeColors.background(context),
        );
      },
    );
  }
}
