// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employe.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EmployeAdapter extends TypeAdapter<Employe> {
  @override
  final int typeId = 0;

  @override
  Employe read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Employe(
      id: fields[0] as String,
      nom: fields[1] as String,
      prenom: fields[2] as String,
      dateNaissance: fields[3] as DateTime,
      codePin: fields[4] as String,
      qrCode: fields[5] as String,
      email: fields[18] as String,
      poste: fields[19] as String,
      telephone: fields[20] as String,
      heureArrivee: fields[6] as DateTime?,
      heureDepart: fields[7] as DateTime?,
      enRetard: fields[8] as bool,
      lettreExplication: fields[9] as String,
      cheminLettreExplication: fields[13] as String?,
      cheminDemandePermission: fields[14] as String?,
      arrivees: (fields[10] as List?)?.cast<DateTime>(),
      departs: (fields[11] as List?)?.cast<DateTime>(),
      retards: (fields[12] as List?)?.cast<DateTime>(),
      ajoutePar: fields[15] as String?,
      isActive: fields[16] as bool,
      dateHeure: fields[17] as DateTime?,
      retardsSemaine: fields[21] as int,
      numeroSemaineDernierRetard: fields[22] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Employe obj) {
    writer
      ..writeByte(23)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.prenom)
      ..writeByte(3)
      ..write(obj.dateNaissance)
      ..writeByte(4)
      ..write(obj.codePin)
      ..writeByte(5)
      ..write(obj.qrCode)
      ..writeByte(6)
      ..write(obj.heureArrivee)
      ..writeByte(7)
      ..write(obj.heureDepart)
      ..writeByte(8)
      ..write(obj.enRetard)
      ..writeByte(9)
      ..write(obj.lettreExplication)
      ..writeByte(10)
      ..write(obj.arrivees)
      ..writeByte(11)
      ..write(obj.departs)
      ..writeByte(12)
      ..write(obj.retards)
      ..writeByte(13)
      ..write(obj.cheminLettreExplication)
      ..writeByte(14)
      ..write(obj.cheminDemandePermission)
      ..writeByte(15)
      ..write(obj.ajoutePar)
      ..writeByte(16)
      ..write(obj.isActive)
      ..writeByte(17)
      ..write(obj.dateHeure)
      ..writeByte(18)
      ..write(obj.email)
      ..writeByte(19)
      ..write(obj.poste)
      ..writeByte(20)
      ..write(obj.telephone)
      ..writeByte(21)
      ..write(obj.retardsSemaine)
      ..writeByte(22)
      ..write(obj.numeroSemaineDernierRetard);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmployeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
