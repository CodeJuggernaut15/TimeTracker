import 'package:flutter/foundation.dart';

import '../models/session.dart';
import '../models/task.dart';
import '../models/user_stats.dart';
import '../models/wake_up_record.dart';
import '../services/storage_service.dart';

/// Holds the gamification state: points, streak, totals, and session history.
class StatsProvider extends ChangeNotifier {
  final StorageService _storage;

  StatsProvider(this._storage);

  static const int pointsPerMinute = 1;

  int get points => _storage.stats.points;
  int get streak => _storage.stats.currentStreak;
  int get totalMinutes => _storage.stats.totalMinutes;
  List<Session> get sessions => _storage.sessions;

  /// Minutes focused in completed sessions today.
  int get todayMinutes {
    final today = _dateKey(DateTime.now());
    return sessions
        .where((s) =>
            s.completed &&
            _dateKey(DateTime.fromMillisecondsSinceEpoch(s.completedAt)) ==
                today)
        .fold(0, (sum, s) => sum + s.minutes);
  }

  /// Records a fully-completed session, awards points, and updates the streak.
  /// Returns the number of points earned.
  Future<int> recordCompleted(Task task, int minutes) async {
    final earned = minutes * pointsPerMinute;
    final now = DateTime.now();

    await _storage.addSession(Session(
      id: now.microsecondsSinceEpoch.toString(),
      taskId: task.id,
      taskName: task.name,
      minutes: minutes,
      pointsEarned: earned,
      completedAt: now.millisecondsSinceEpoch,
      completed: true,
    ));

    final stats = _storage.stats;
    stats.points += earned;
    stats.totalMinutes += minutes;
    _bumpStreak(stats, now);
    await _storage.saveStats(stats);

    notifyListeners();
    return earned;
  }

  /// Records an abandoned session for history (no points, no streak change).
  Future<void> recordAbandoned(Task task, int minutes) async {
    final now = DateTime.now();
    await _storage.addSession(Session(
      id: now.microsecondsSinceEpoch.toString(),
      taskId: task.id,
      taskName: task.name,
      minutes: minutes,
      pointsEarned: 0,
      completedAt: now.millisecondsSinceEpoch,
      completed: false,
    ));
    notifyListeners();
  }

  /// Records a manual time entry for any task at a specific date.
  Future<int> logManualTime(Task task, int minutes, DateTime date) async {
    final earned = minutes * pointsPerMinute;
    final id = DateTime.now().microsecondsSinceEpoch.toString();

    await _storage.addSession(Session(
      id: id,
      taskId: task.id,
      taskName: task.name,
      minutes: minutes,
      pointsEarned: earned,
      completedAt: date.millisecondsSinceEpoch,
      completed: true,
    ));

    final stats = _storage.stats;
    stats.points += earned;
    stats.totalMinutes += minutes;

    final today = _dateKey(DateTime.now());
    if (_dateKey(date) == today) {
      _bumpStreak(stats, DateTime.now());
    }
    await _storage.saveStats(stats);

    notifyListeners();
    return earned;
  }

  // --- Wake-up Time Tracking ----------------------------------------------

  List<WakeUpRecord> get wakeUpRecords => _storage.wakeUpRecords;

  /// Returns the record representing the earliest (fastest) wake-up time.
  WakeUpRecord? get bestWakeUpTime {
    final records = wakeUpRecords;
    if (records.isEmpty) return null;
    return records.reduce((curr, next) {
      final currMinutes = curr.hour * 60 + curr.minute;
      final nextMinutes = next.hour * 60 + next.minute;
      return currMinutes < nextMinutes ? curr : next;
    });
  }

  /// Logs a wake-up time for a specific day.
  Future<void> logWakeUpTime(int hour, int minute, DateTime date) async {
    final dateStr = _dateKey(date);
    final dt = DateTime(date.year, date.month, date.day, hour, minute);
    final record = WakeUpRecord(
      date: dateStr,
      hour: hour,
      minute: minute,
      timestamp: dt.millisecondsSinceEpoch,
    );
    await _storage.saveWakeUpRecord(record);
    notifyListeners();
  }

  /// Checks if wake-up time has already been logged today.
  bool get hasLoggedWakeUpToday {
    final today = _dateKey(DateTime.now());
    return wakeUpRecords.any((r) => r.date == today);
  }

  void _bumpStreak(UserStats stats, DateTime now) {
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));

    if (stats.lastActiveDate == today) {
      // Already counted a session today; streak unchanged.
    } else if (stats.lastActiveDate == yesterday) {
      stats.currentStreak += 1;
    } else {
      stats.currentStreak = 1;
    }
    stats.lastActiveDate = today;
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
