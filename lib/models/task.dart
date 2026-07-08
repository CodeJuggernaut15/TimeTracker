import 'package:hive/hive.dart';

/// A reusable task the user can run focus sessions against.
@HiveType(typeId: 0)
class Task extends HiveObject {
  String id;
  String name;

  /// Focus duration in minutes for one session of this task.
  int durationMinutes;

  /// Millis since epoch when the task was created (for stable ordering).
  int createdAt;

  /// Whether this is a special task with a custom reward.
  bool isSpecial;

  /// The custom reward text associated with this special task.
  String rewardText;

  /// The category name of the task (e.g., Job, Cooking, Television, Study, Exercise, General).
  String category;

  /// Whether this task has been completed/marked as done.
  bool isCompleted;

  Task({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.createdAt,
    this.isSpecial = false,
    this.rewardText = '',
    this.category = 'General',
    this.isCompleted = false,
  });
}

/// Hand-written Hive adapter (kept in sync with [Task]'s fields).
class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      name: fields[1] as String,
      durationMinutes: fields[2] as int,
      createdAt: fields[3] as int,
      isSpecial: (fields[4] as bool?) ?? false,
      rewardText: (fields[5] as String?) ?? '',
      category: (fields[6] as String?) ?? 'General',
      isCompleted: (fields[7] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.durationMinutes)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.isSpecial)
      ..writeByte(5)
      ..write(obj.rewardText)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.isCompleted);
  }
}
