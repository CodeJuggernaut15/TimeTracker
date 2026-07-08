import 'package:hive/hive.dart';

/// A completed (or abandoned) focus session record, used for stats/history.
@HiveType(typeId: 1)
class Session extends HiveObject {
  String id;
  String taskId;
  String taskName;

  /// Minutes actually focused before completion.
  int minutes;

  /// Points awarded for this session.
  int pointsEarned;

  /// Millis since epoch when the session completed.
  int completedAt;

  /// Whether the user finished the full duration (true) or gave up (false).
  bool completed;

  Session({
    required this.id,
    required this.taskId,
    required this.taskName,
    required this.minutes,
    required this.pointsEarned,
    required this.completedAt,
    required this.completed,
  });
}

/// Hand-written Hive adapter (kept in sync with [Session]'s fields).
class SessionAdapter extends TypeAdapter<Session> {
  @override
  final int typeId = 1;

  @override
  Session read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return Session(
      id: fields[0] as String,
      taskId: fields[1] as String,
      taskName: fields[2] as String,
      minutes: fields[3] as int,
      pointsEarned: fields[4] as int,
      completedAt: fields[5] as int,
      completed: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Session obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.taskId)
      ..writeByte(2)
      ..write(obj.taskName)
      ..writeByte(3)
      ..write(obj.minutes)
      ..writeByte(4)
      ..write(obj.pointsEarned)
      ..writeByte(5)
      ..write(obj.completedAt)
      ..writeByte(6)
      ..write(obj.completed);
  }
}
