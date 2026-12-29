import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';
import 'package:vocab_trainer_app/misc/util.dart';
import 'package:vocab_trainer_app/models/notification_schedule.dart';
import 'package:vocab_trainer_app/models/term.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const String _channelId = 'daily_reminders';
  static const String _channelName = 'Study Reminders';
  static const String _channelDescription =
      'Scheduled daily reminders to practice vocabulary.';
  static const int _baseNotificationId = 100;
  // Pre-schedule up to 30 upcoming days (safely under iOS's 64 pending limit).
  static const int _daysAhead = 30;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (!_isSupportedPlatform || _initialized) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Could not resolve local timezone, defaulting to UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (!_isSupportedPlatform) return false;
    await initialize();

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    }

    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return false;
  }

  /// Counts how many non-learned terms will be due on or before [targetDay].
  static int countTermsDueOn(
    List<Term> terms,
    List<int> reviewIntervals,
    DateTime targetDay,
  ) {
    if (reviewIntervals.isEmpty) return 0;
    final targetStandard = standardizeTime(
      DateTime(targetDay.year, targetDay.month, targetDay.day),
    );
    int count = 0;
    for (final term in terms) {
      if (term.scheduleIndex >= reviewIntervals.length) continue;
      final waitDays = reviewIntervals[term.scheduleIndex];
      final nextCheck = standardizeTime(
        term.lastChecked.add(Duration(days: waitDays)),
      );
      if (!nextCheck.isAfter(targetStandard)) {
        count++;
      }
    }
    return count;
  }

  /// Cancels any previously scheduled reminders and schedules one-shot
  /// notifications for the upcoming [_daysAhead] days ONLY on days where at
  /// least one term is due, displaying the exact due count in the body.
  Future<void> syncUpcomingReminders({
    required List<Term> terms,
    Map<int, DayReminder>? schedule,
    List<int>? reviewIntervals,
  }) async {
    if (!_isSupportedPlatform) return;
    await initialize();

    final sp = SPHelper();
    final activeSchedule = schedule ?? sp.notificationSchedule;
    final intervals = reviewIntervals ?? sp.schedule;

    // Clear all previously scheduled reminder IDs.
    for (int offset = 0; offset < _daysAhead; offset++) {
      await _plugin.cancel(id: _baseNotificationId + offset);
    }

    if (!activeSchedule.values.any((r) => r.enabled)) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final now = tz.TZDateTime.now(tz.local);

    for (int offset = 0; offset < _daysAhead; offset++) {
      final day = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + offset,
      );
      final reminder = activeSchedule[day.weekday];
      if (reminder == null || !reminder.enabled) continue;

      final fireTime = tz.TZDateTime(
        tz.local,
        day.year,
        day.month,
        day.day,
        reminder.hour,
        reminder.minute,
      );
      if (!fireTime.isAfter(now)) continue;

      final dueCount = countTermsDueOn(terms, intervals, day);
      if (dueCount <= 0) continue;

      final wordLabel = dueCount == 1 ? 'word' : 'words';
      await _plugin.zonedSchedule(
        id: _baseNotificationId + offset,
        title: 'Time to practice!',
        body: 'You have $dueCount $wordLabel to review.',
        scheduledDate: fireTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
