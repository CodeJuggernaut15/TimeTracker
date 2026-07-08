import 'package:hive_flutter/hive_flutter.dart';

import '../models/session.dart';
import '../models/task.dart';
import '../models/user_stats.dart';
import '../models/wake_up_record.dart';

/// Thin wrapper around Hive that owns box lifecycle and exposes typed access.
///
/// Call [init] once at startup before [runApp].
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const String _tasksBox = 'tasks';
  static const String _sessionsBox = 'sessions';
  static const String _statsBox = 'stats';
  static const String _statsKey = 'main';
  static const String _wakeUpBox = 'wakeup';

  late Box<Task> _tasks;
  late Box<Session> _sessions;
  late Box<UserStats> _stats;
  late Box<WakeUpRecord> _wakeUpRecords;

  Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(SessionAdapter());
    Hive.registerAdapter(UserStatsAdapter());
    Hive.registerAdapter(WakeUpRecordAdapter());

    _tasks = await Hive.openBox<Task>(_tasksBox);
    _sessions = await Hive.openBox<Session>(_sessionsBox);
    _stats = await Hive.openBox<UserStats>(_statsBox);
    _wakeUpRecords = await Hive.openBox<WakeUpRecord>(_wakeUpBox);

    // Seed the single stats record on first launch.
    if (!_stats.containsKey(_statsKey)) {
      await _stats.put(_statsKey, UserStats());
    }
  }

  // --- Tasks ---------------------------------------------------------------

  List<Task> get tasks {
    final list = _tasks.values.toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Future<void> saveTask(Task task) => _tasks.put(task.id, task);

  Future<void> deleteTask(String id) => _tasks.delete(id);

  // --- Sessions ------------------------------------------------------------

  List<Session> get sessions {
    final list = _sessions.values.toList();
    list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return list;
  }

  Future<void> addSession(Session session) => _sessions.put(session.id, session);

  // --- Stats ---------------------------------------------------------------

  UserStats get stats => _stats.get(_statsKey)!;

  Future<void> saveStats(UserStats stats) => _stats.put(_statsKey, stats);

  // --- Wake Up Records -----------------------------------------------------

  List<WakeUpRecord> get wakeUpRecords {
    final list = _wakeUpRecords.values.toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  Future<void> saveWakeUpRecord(WakeUpRecord record) =>
      _wakeUpRecords.put(record.date, record);
}
