// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_note.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyNoteAdapter extends TypeAdapter<DailyNote> {
  @override
  final int typeId = 3;

  @override
  DailyNote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyNote(
      dateKey: fields[0] as String,
      note: fields[1] as String?,
      painLevel: fields[2] as int?,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyNote obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.dateKey)
      ..writeByte(1)
      ..write(obj.note)
      ..writeByte(2)
      ..write(obj.painLevel)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyNoteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
