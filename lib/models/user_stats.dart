import 'package:hive/hive.dart';

/// Singleton-ish progress record for the player (one instance, key `main`).
@HiveType(typeId: 2)
class UserStats extends HiveObject {
  /// Total reward points earned across all sessions.
  int points;

  /// Current consecutive-day focus streak.
  int currentStreak;

  /// Date (yyyy-mm-dd) of the last day a session was completed, or null.
  String? lastActiveDate;

  /// Total minutes focused across all completed sessions.
  int totalMinutes;

  UserStats({
    this.points = 0,
    this.currentStreak = 0,
    this.lastActiveDate,
    this.totalMinutes = 0,
  });
}

/// Hand-written Hive adapter (kept in sync with [UserStats]'s fields).
class UserStatsAdapter extends TypeAdapter<UserStats> {
  @override
  final int typeId = 2;

  @override
  UserStats read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return UserStats(
      points: fields[0] as int,
      currentStreak: fields[1] as int,
      lastActiveDate: fields[2] as String?,
      totalMinutes: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, UserStats obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.points)
      ..writeByte(1)
      ..write(obj.currentStreak)
      ..writeByte(2)
      ..write(obj.lastActiveDate)
      ..writeByte(3)
      ..write(obj.totalMinutes);
  }
}
