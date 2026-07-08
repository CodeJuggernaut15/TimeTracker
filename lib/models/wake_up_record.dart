import 'package:hive/hive.dart';

/// A daily record of the user's wake-up time.
@HiveType(typeId: 3)
class WakeUpRecord extends HiveObject {
  /// Date string formatted as 'yyyy-MM-dd' to ensure one entry per day.
  String date;

  /// The hour (0-23) the user woke up.
  int hour;

  /// The minute (0-59) the user woke up.
  int minute;

  /// Milliseconds since epoch for this wake-up timestamp.
  int timestamp;

  WakeUpRecord({
    required this.date,
    required this.hour,
    required this.minute,
    required this.timestamp,
  });
}

/// Hand-written Hive adapter for WakeUpRecord.
class WakeUpRecordAdapter extends TypeAdapter<WakeUpRecord> {
  @override
  final int typeId = 3;

  @override
  WakeUpRecord read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return WakeUpRecord(
      date: fields[0] as String,
      hour: fields[1] as int,
      minute: fields[2] as int,
      timestamp: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WakeUpRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.hour)
      ..writeByte(2)
      ..write(obj.minute)
      ..writeByte(3)
      ..write(obj.timestamp);
  }
}
