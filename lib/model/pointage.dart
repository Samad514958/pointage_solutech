import 'package:hive/hive.dart';

part 'pointage.g.dart';

@HiveType(typeId: 1)
class Pointage extends HiveObject {
  @HiveField(0)
  String employeId;

  @HiveField(1)
  DateTime dateHeure;

  @HiveField(2)
  DateTime? heureDepart;

  @HiveField(3)
  bool enRetard;

  @HiveField(4)
  String? lettreExplication;

  @HiveField(5)
  String? demandePermission;

  Pointage({
    required this.employeId,
    required this.dateHeure,
    this.heureDepart,
    this.enRetard = false,
    this.lettreExplication,
    this.demandePermission,
  });
}
