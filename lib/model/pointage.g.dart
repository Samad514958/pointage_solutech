// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pointage.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PointageAdapter extends TypeAdapter<Pointage> {
  @override
  final int typeId = 1;

  @override
  Pointage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Pointage(
      employeId: fields[0] as String,
      dateHeure: fields[1] as DateTime,
      heureDepart: fields[2] as DateTime?,
      enRetard: fields[3] as bool,
      lettreExplication: fields[4] as String?,
      demandePermission: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Pointage obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.employeId)
      ..writeByte(1)
      ..write(obj.dateHeure)
      ..writeByte(2)
      ..write(obj.heureDepart)
      ..writeByte(3)
      ..write(obj.enRetard)
      ..writeByte(4)
      ..write(obj.lettreExplication)
      ..writeByte(5)
      ..write(obj.demandePermission);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PointageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
