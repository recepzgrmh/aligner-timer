// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_summary.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailySummaryAdapter extends TypeAdapter<DailySummary> {
  @override
  final int typeId = 2;

  @override
  DailySummary read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailySummary(
      dateKey: fields[0] as String,
      totalWearMinutes: fields[1] as int,
      goalAchieved: fields[2] as bool,
      sessionIds: (fields[3] as List).cast<String>(),
      dailyTargetMinutes: fields[4] as int,
      alignerNumber: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, DailySummary obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.dateKey)
      ..writeByte(1)
      ..write(obj.totalWearMinutes)
      ..writeByte(2)
      ..write(obj.goalAchieved)
      ..writeByte(3)
      ..write(obj.sessionIds)
      ..writeByte(4)
      ..write(obj.dailyTargetMinutes)
      ..writeByte(5)
      ..write(obj.alignerNumber);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummaryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
