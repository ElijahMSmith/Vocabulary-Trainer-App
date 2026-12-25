import 'package:material_ui/material_ui.dart';

class DayReminder {
  final bool enabled;
  final int hour;
  final int minute;

  const DayReminder({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  DayReminder copyWith({bool? enabled, int? hour, int? minute}) {
    return DayReminder(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  /// Compact serialized format: "1|19|0" (enabled|hour|minute)
  String serialize() => '${enabled ? 1 : 0}|$hour|$minute';

  static DayReminder? deserialize(String raw) {
    final parts = raw.split('|');
    if (parts.length != 3) return null;
    final enabledFlag = int.tryParse(parts[0]);
    final h = int.tryParse(parts[1]);
    final m = int.tryParse(parts[2]);
    if (enabledFlag == null || h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return DayReminder(enabled: enabledFlag == 1, hour: h, minute: m);
  }
}

const Map<int, String> weekdayNames = {
  DateTime.monday: 'Monday',
  DateTime.tuesday: 'Tuesday',
  DateTime.wednesday: 'Wednesday',
  DateTime.thursday: 'Thursday',
  DateTime.friday: 'Friday',
  DateTime.saturday: 'Saturday',
  DateTime.sunday: 'Sunday',
};

Map<int, DayReminder> defaultNotificationSchedule() {
  return {
    DateTime.monday: const DayReminder(enabled: false, hour: 19, minute: 0),
    DateTime.tuesday: const DayReminder(enabled: false, hour: 19, minute: 0),
    DateTime.wednesday: const DayReminder(enabled: false, hour: 19, minute: 0),
    DateTime.thursday: const DayReminder(enabled: false, hour: 19, minute: 0),
    DateTime.friday: const DayReminder(enabled: false, hour: 19, minute: 0),
    DateTime.saturday: const DayReminder(enabled: false, hour: 10, minute: 0),
    DateTime.sunday: const DayReminder(enabled: false, hour: 10, minute: 0),
  };
}
