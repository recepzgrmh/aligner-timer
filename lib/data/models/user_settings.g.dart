// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserSettingsAdapter extends TypeAdapter<UserSettings> {
  @override
  final int typeId = 0;

  @override
  UserSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSettings(
      dailyTargetMinutes: fields[0] as int,
      daysPerAligner: fields[1] as int,
      currentAlignerNumber: fields[2] as int,
      treatmentStartDate: fields[3] as DateTime,
      morningReminderHour: fields[4] as int,
      morningReminderMinute: fields[5] as int,
      eveningReminderHour: fields[6] as int,
      eveningReminderMinute: fields[7] as int,
      notificationsEnabled: fields[8] as bool,
      onboardingCompleted: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, UserSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.dailyTargetMinutes)
      ..writeByte(1)
      ..write(obj.daysPerAligner)
      ..writeByte(2)
      ..write(obj.currentAlignerNumber)
      ..writeByte(3)
      ..write(obj.treatmentStartDate)
      ..writeByte(4)
      ..write(obj.morningReminderHour)
      ..writeByte(5)
      ..write(obj.morningReminderMinute)
      ..writeByte(6)
      ..write(obj.eveningReminderHour)
      ..writeByte(7)
      ..write(obj.eveningReminderMinute)
      ..writeByte(8)
      ..write(obj.notificationsEnabled)
      ..writeByte(9)
      ..write(obj.onboardingCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
