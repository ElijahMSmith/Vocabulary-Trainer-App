import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/notification_service.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/pages/manage_sets.dart';
import 'package:vocab_trainer_app/pages/notifications.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';
import 'package:vocab_trainer_app/widgets/overlays/confirmation_dialogue.dart';
import 'package:vocab_trainer_app/widgets/overlays/schedule_editor_dialog.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final SPHelper sp = SPHelper();
  final DBHelper db = DBHelper();

  Future<void> _editSchedule() async {
    final updated = await showScheduleEditorDialog(
      context,
      initialSchedule: sp.schedule,
    );
    if (updated == null || !mounted) return;
    final success = await sp.updateSchedule(updated);
    if (!mounted) return;
    if (success) {
      final model = Provider.of<TermListModel>(context, listen: false);
      await NotificationService().syncUpcomingReminders(
        terms: model.terms,
        reviewIntervals: updated,
      );
      if (!mounted) return;
      Toast.success('Updated practice schedule.', context);
      setState(() {});
    } else {
      Toast.error('Failed to save schedule.', context);
    }
  }

  String _schedulePreview() {
    final sched = sp.schedule;
    if (sched.isEmpty) return 'None';
    if (sched.length <= 4) return sched.join(', ');
    return '${sched.take(4).join(', ')}…';
  }

  String _notificationsPreview() {
    final enabledCount =
        sp.notificationSchedule.values.where((r) => r.enabled).length;
    if (enabledCount == 0) return 'Off';
    if (enabledCount == 7) return 'Daily';
    return '$enabledCount days';
  }

  Widget _sectionLabel(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 7, top: 14),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: color ?? ThemeColors.muted(context),
        ),
      ),
    );
  }

  Widget _groupCard(List<Widget> rows) {
    final surface = ThemeColors.surface(context);
    final border = ThemeColors.border(context, 0.14);
    final children = <Widget>[];
    for (int i = 0; i < rows.length; i++) {
      children.add(rows[i]);
      if (i < rows.length - 1) {
        children.add(Divider(height: 1, thickness: 1, color: border));
      }
    }
    return Container(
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
      child: Column(children: children),
    );
  }

  Widget _rowTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    Color? labelColor,
    String? trailingText,
    Widget? trailingWidget,
    VoidCallback? onTap,
    bool dangerous = false,
  }) {
    final isDark = ThemeColors.isDark(context);
    final bgAlpha = isDark ? 0.16 : 0.10;
    final rowContent = ConstrainedBox(
      constraints: BoxConstraints(minHeight: subtitle != null ? 58 : 50),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 13,
          vertical: subtitle != null ? 9 : 0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: bgAlpha),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: labelColor ?? ThemeColors.onSurface(context),
                      height: 1.2,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeColors.muted(context),
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText,
                style: TextStyle(
                  fontSize: 12.5,
                  color: ThemeColors.muted(context),
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (trailingWidget != null)
              trailingWidget
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: dangerous
                    ? ThemeColors.accentRed(context)
                    : ThemeColors.hint(context),
              ),
          ],
        ),
      ),
    );

    if (onTap == null) return rowContent;
    return InkWell(onTap: onTap, child: rowContent);
  }

  Widget _switchRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final accent = ThemeColors.accentPurple(context);
    return _rowTile(
      icon: icon,
      iconColor: iconColor,
      label: label,
      subtitle: subtitle,
      trailingWidget: Transform.scale(
        scale: 0.85,
        child: Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: accent,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: onChanged,
        ),
      ),
      onTap: () => onChanged(!value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purple = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final green = ThemeColors.accentGreen(context);
    final red = ThemeColors.accentRed(context);

    return Consumer<TermListModel>(
      builder: (context, termModel, child) {
        final setCount = termModel.sets.length;
        return Scaffold(
          backgroundColor: ThemeColors.background(context),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Settings",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: ThemeColors.onSurface(context),
                    ),
                  ),
                  _sectionLabel("PRACTICE & CONTENT"),
                  _groupCard([
                    _rowTile(
                      icon: Icons.schedule_rounded,
                      iconColor: purple,
                      label: "Practice Schedule",
                      trailingText: _schedulePreview(),
                      onTap: _editSchedule,
                    ),
                    _rowTile(
                      icon: Icons.label_outline_rounded,
                      iconColor: blue,
                      label: "Manage Sets / Tags",
                      trailingText:
                          "$setCount ${setCount == 1 ? "set" : "sets"}",
                      onTap: () {
                        Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => const ManageSetsPage(),
                          ),
                        );
                      },
                    ),
                    _rowTile(
                      icon: Icons.notifications_none_rounded,
                      iconColor: green,
                      label: "Notifications",
                      trailingText: _notificationsPreview(),
                      onTap: () async {
                        await Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => const NotificationsPage(),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                  ]),
                  _sectionLabel("PREFERENCES"),
                  _groupCard([
                    _switchRow(
                      icon: Icons.restart_alt_rounded,
                      iconColor: purple,
                      label: "Reset After Miss",
                      subtitle: "Restart review schedule when you miss a word",
                      value: sp.resetAfterMiss,
                      onChanged: (newVal) {
                        setState(() => sp.updateResetAfterMiss(newVal));
                      },
                    ),
                    _switchRow(
                      icon: Icons.text_fields_rounded,
                      iconColor: blue,
                      label: "Case-Sensitive Grading",
                      subtitle: "Require exact uppercase and lowercase",
                      value: sp.caseSensitiveGrading,
                      onChanged: (newVal) {
                        setState(() => sp.updateCaseSensitiveGrading(newVal));
                      },
                    ),
                    _switchRow(
                      icon: Icons.dark_mode_outlined,
                      iconColor: purple,
                      label: "Dark Theme",
                      value: termModel.useDarkTheme,
                      onChanged: (newVal) {
                        sp.updateUseDarkTheme(newVal);
                        termModel.setDarkTheme(newVal);
                      },
                    ),
                  ]),
                  _sectionLabel("DANGER ZONE", color: red),
                  _groupCard([
                    _rowTile(
                      icon: Icons.replay_rounded,
                      iconColor: red,
                      label: "Reset All Term Schedules",
                      labelColor: red,
                      dangerous: true,
                      onTap: () {
                        ConfirmationDialogue(
                          bodyText:
                              "You must confirm this reset. This action is irreversible!",
                          friendly: false,
                          hasWrittenConfirmation: true,
                          onConfirm: () async {
                            bool success = await db.resetAllWaits();
                            if (!context.mounted) return;
                            if (success) {
                              Toast.success("Successfully reset.", context);
                              termModel.resetTermWaits();
                            } else {
                              Toast.error("Reset failed.", context);
                            }
                          },
                        ).show(context);
                      },
                    ),
                    _rowTile(
                      icon: Icons.delete_outline_rounded,
                      iconColor: red,
                      label: "Delete All Terms",
                      labelColor: red,
                      dangerous: true,
                      onTap: () {
                        ConfirmationDialogue(
                          bodyText:
                              "You must confirm this deletion. This action is irreversible!",
                          friendly: false,
                          hasWrittenConfirmation: true,
                          onConfirm: () async {
                            bool success = await db.deleteAllTerms();
                            if (!context.mounted) return;
                            if (success) {
                              Toast.success("Successfully deleted.", context);
                              termModel.clear();
                            } else {
                              Toast.error("Deletion failed.", context);
                            }
                          },
                        ).show(context);
                      },
                    ),
                  ]),
                  const SizedBox(height: 18),
                  Text(
                    "Vocab Trainer v1.0.0 · ${termModel.terms.length} terms saved locally",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: ThemeColors.hint(context),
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
