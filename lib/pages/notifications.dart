import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/notification_service.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/models/notification_schedule.dart';
import 'package:vocab_trainer_app/widgets/miscellaneous/app_bar.dart';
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
    await NotificationService().syncWeeklySchedule(_schedule);
    if (!mounted) return;
    Toast.success('Saved notification schedule', context);
    Navigator.pop(context);
  }

  Widget _quickPresetButton(String label, List<int> days, TimeOfDay initial) {
    final accent = ThemeColors.accentPurple(context);
    return Expanded(
      child: OutlinedButton(
        onPressed: () => _applyToDays(days, initial),
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: accent.withValues(alpha: 0.45)),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = ThemeColors.surface(context);
    final fg = ThemeColors.onSurface(context);
    final muted = ThemeColors.muted(context);
    final border = ThemeColors.border(context);
    final accent = ThemeColors.accentPurple(context);

    return Scaffold(
      backgroundColor: ThemeColors.background(context),
      appBar: ThemedAppBar('Notifications'),
      body: Padding(
        padding: const EdgeInsets.all(14),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUICK SET',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 10),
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
                      const SizedBox(width: 8),
                      _quickPresetButton(
                        'Weekends',
                        const [DateTime.saturday, DateTime.sunday],
                        const TimeOfDay(hour: 10, minute: 0),
                      ),
                      const SizedBox(width: 8),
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
              child: ListView.separated(
                itemCount: 7,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final weekday = DateTime.monday + index;
                  final reminder = _schedule[weekday]!;
                  final dayName = weekdayNames[weekday]!;
                  final formattedTime =
                      reminder.timeOfDay.format(context);

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            dayName,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: reminder.enabled ? fg : muted,
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _pickTimeForDay(weekday),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: reminder.enabled
                                  ? accent.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: reminder.enabled
                                    ? accent.withValues(alpha: 0.45)
                                    : border,
                              ),
                            ),
                            child: Text(
                              formattedTime,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: reminder.enabled ? accent : muted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Switch(
                          value: reminder.enabled,
                          activeThumbColor: accent,
                          onChanged: (val) {
                            setState(() {
                              _schedule[weekday] =
                                  reminder.copyWith(enabled: val);
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Reminders are scheduled locally on Android and iOS using your device timezone.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: muted),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: const Text(
                'Save Reminder Schedule',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
