import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocab_trainer_app/misc/util.dart';
import 'package:vocab_trainer_app/models/notification_schedule.dart';

const List<int> DEFAULT_SCHEDULE = [0, 1, 3, 7, 7, 14, 30, 365];

class SPHelper {
  static final SPHelper _instance = SPHelper._internal();
  SharedPreferences? _prefs;

  List<int> _schedule = DEFAULT_SCHEDULE;
  bool _resetAfterMiss = true;
  bool _caseSensitiveGrading = false;
  bool _useDarkTheme = false;
  String _defaultTermLanguage = "English";
  String _defaultDefinitionLanguage = "English";
  Map<int, DayReminder> _notificationSchedule = defaultNotificationSchedule();

  factory SPHelper() {
    return _instance;
  }

  SPHelper._internal();

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    List<String>? retrieved = _prefs!.getStringList("schedule");
    if (retrieved != null)
      _schedule = stringListToIntList(retrieved);
    else
      _schedule = DEFAULT_SCHEDULE;

    _resetAfterMiss = _prefs!.getBool("resetAfterMiss") ?? true;
    _caseSensitiveGrading = _prefs!.getBool("caseSensitiveGrading") ?? false;
    _useDarkTheme = _prefs!.getBool("useDarkTheme") ?? false;
    _defaultTermLanguage =
        _prefs!.getString("defaultTermLanguage") ?? "English";
    _defaultDefinitionLanguage =
        _prefs!.getString("defaultDefinitionLanguage") ?? "English";

    final savedNotifs = _prefs!.getStringList("notificationSchedule");
    final defaults = defaultNotificationSchedule();
    if (savedNotifs != null && savedNotifs.length == 7) {
      for (int i = 0; i < 7; i++) {
        final weekday = DateTime.monday + i;
        final parsed = DayReminder.deserialize(savedNotifs[i]);
        if (parsed != null) defaults[weekday] = parsed;
      }
    }
    _notificationSchedule = defaults;
  }

  bool get isReady {
    return _prefs != null;
  }

  List<int> get schedule {
    return _schedule;
  }

  Future<bool> updateSchedule(List<int> newSchedule) async {
    bool success = await _prefs!
        .setStringList("schedule", intListToStringList(newSchedule));
    if (success) _schedule = newSchedule;

    return success;
  }

  bool get resetAfterMiss {
    return _resetAfterMiss;
  }

  Future<bool> updateResetAfterMiss(bool newVal) async {
    bool success = await _prefs!.setBool("resetAfterMiss", newVal);
    if (success) _resetAfterMiss = newVal;

    return success;
  }

  bool get caseSensitiveGrading {
    return _caseSensitiveGrading;
  }

  Future<bool> updateCaseSensitiveGrading(bool newVal) async {
    bool success = await _prefs!.setBool("caseSensitiveGrading", newVal);
    if (success) _caseSensitiveGrading = newVal;

    return success;
  }

  bool get useDarkTheme {
    return _useDarkTheme;
  }

  Future<bool> updateUseDarkTheme(bool newVal) async {
    bool success = await _prefs!.setBool("useDarkTheme", newVal);
    if (success) _useDarkTheme = newVal;

    return success;
  }

  String get defaultTermLanguage {
    return _defaultTermLanguage;
  }

  String get defaultDefinitionLanguage {
    return _defaultDefinitionLanguage;
  }

  Future<bool> updateMostRecentTermLanguages(
    String newTermLanguage,
    String newDefinitionLanguage,
  ) async {
    bool termSuccess =
        await _prefs!.setString("defaultTermLanguage", newTermLanguage);
    if (termSuccess) _defaultTermLanguage = newTermLanguage;

    bool defSuccess = await _prefs!
        .setString("defaultDefinitionLanguage", newDefinitionLanguage);
    if (defSuccess) _defaultDefinitionLanguage = newDefinitionLanguage;

    return termSuccess && defSuccess;
  }

  Map<int, DayReminder> get notificationSchedule => _notificationSchedule;

  Future<bool> updateNotificationSchedule(
    Map<int, DayReminder> newSchedule,
  ) async {
    final encoded = [
      for (int i = 0; i < 7; i++)
        (newSchedule[DateTime.monday + i] ??
                defaultNotificationSchedule()[DateTime.monday + i]!)
            .serialize(),
    ];
    final success =
        await _prefs!.setStringList("notificationSchedule", encoded);
    if (success) {
      _notificationSchedule = Map<int, DayReminder>.from(newSchedule);
    }
    return success;
  }
}
