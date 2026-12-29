import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/notification_service.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/notification_schedule.dart';
import 'package:vocab_trainer_app/models/term_list.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/toast.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final SPHelper _sp = SPHelper();
  late Map<int, DayReminder> _schedule;

  @override
  void initState() {
    super.initState();
    _schedule = Map<int, DayReminder>.from(_sp.notificationSchedule);
  }

  Future<void> _pickTimeForDay(int weekday) async {
    final current = _schedule[weekday]!;
    final picked = await showTimePicker(
      context: context,
      initialTime: current.timeOfDay,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _schedule[weekday] = current.copyWith(
        enabled: true,
        hour: picked.hour,
        minute: picked.minute,
      );
    });
  }

  Future<void> _applyToDays(List<int> days, TimeOfDay initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      for (final day in days) {
        _schedule[day] = DayReminder(
          enabled: true,
          hour: picked.hour,
          minute: picked.minute,
        );
      }
    });
  }

  Future<void> _save() async {
    final ok = await _sp.updateNotificationSchedule(_schedule);
    if (!mounted) return;
    if (!ok) {
      Toast.error('Failed to save schedule', context);
      return;
    }

    final anyEnabled = _schedule.values.any((r) => r.enabled);
    if (anyEnabled) {
      await NotificationService().requestPermissions();
    }
    if (!mounted) return;
    final model = Provider.of<TermListModel>(context, listen: false);
    await NotificationService().syncUpcomingReminders(
      terms: model.terms,
      schedule: _schedule,
      reviewIntervals: _sp.schedule,
    );
    if (!mounted) return;
    Toast.success('Saved notification schedule', context);
    Navigator.pop(context);
  }

  Widget _quickPresetButton(String label, List<int> days, TimeOfDay initial) {
    final accent = ThemeColors.accentPurple(context);
    final isDark = ThemeColors.isDark(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _applyToDays(days, initial),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = ThemeColors.surface(context);
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context, 0.14);
    final accent = ThemeColors.accentPurple(context);
    final blue = ThemeColors.accentBlue(context);
    final isDark = ThemeColors.isDark(context);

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
                  Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: fg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QUICK SET',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        _quickPresetButton(
                          'Weekdays',
                          const [
                            DateTime.monday,
                            DateTime.tuesday,
                            DateTime.wednesday,
                            DateTime.thursday,
                            DateTime.friday,
                          ],
                          const TimeOfDay(hour: 19, minute: 0),
                        ),
                        const SizedBox(width: 7),
                        _quickPresetButton(
                          'Weekends',
                          const [DateTime.saturday, DateTime.sunday],
                          const TimeOfDay(hour: 10, minute: 0),
                        ),
                        const SizedBox(width: 7),
                        _quickPresetButton(
                          'All Days',
                          const [
                            DateTime.monday,
                            DateTime.tuesday,
                            DateTime.wednesday,
                            DateTime.thursday,
                            DateTime.friday,
                            DateTime.saturday,
                            DateTime.sunday,
                          ],
                          const TimeOfDay(hour: 19, minute: 0),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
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
                            for (int i = 0; i < 7; i++) ...[
                              Builder(
                                builder: (context) {
                                  final weekday = DateTime.monday + i;
                                  final reminder = _schedule[weekday]!;
                                  final dayName = weekdayNames[weekday]!;
                                  final formattedTime =
                                      reminder.timeOfDay.format(context);
                                  return SizedBox(
                                    height: 48,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              dayName,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: reminder.enabled
                                                    ? fg
                                                    : muted,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () =>
                                                _pickTimeForDay(weekday),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: reminder.enabled
                                                    ? accent.withValues(
                                                        alpha: isDark
                                                            ? 0.16
                                                            : 0.10,
                                                      )
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: reminder.enabled
                                                      ? accent.withValues(
                                                          alpha: 0.42)
                                                      : border,
                                                ),
                                              ),
                                              child: Text(
                                                formattedTime,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: reminder.enabled
                                                      ? accent
                                                      : muted,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Transform.scale(
                                            scale: 0.85,
                                            child: Switch(
                                              value: reminder.enabled,
                                              activeThumbColor: Colors.white,
                                              activeTrackColor: accent,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              onChanged: (val) {
                                                setState(() {
                                                  _schedule[weekday] = reminder
                                                      .copyWith(enabled: val);
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (i < 6)
                                Divider(
                                    height: 1, thickness: 1, color: border),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Scheduled locally on Android and iOS using your device timezone.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text(
                  'Save Reminder Schedule',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
