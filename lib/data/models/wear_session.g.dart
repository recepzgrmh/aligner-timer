// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wear_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WearSessionAdapter extends TypeAdapter<WearSession> {
  @override
  final int typeId = 1;

  @override
  WearSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WearSession(
      id: fields[0] as String,
      startTime: fields[1] as DateTime,
      endTime: fields[2] as DateTime?,
      isActive: fields[3] as bool,
      dateKey: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WearSession obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.isActive)
      ..writeByte(4)
      ..write(obj.dateKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WearSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
