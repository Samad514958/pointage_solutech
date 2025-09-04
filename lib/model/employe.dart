import 'package:hive/hive.dart';

part 'employe.g.dart';

@HiveType(typeId: 0)
class Employe extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String nom;

  @HiveField(2)
  String prenom;

  @HiveField(3)
  DateTime dateNaissance;

  @HiveField(4)
  String codePin;

  @HiveField(5)
  String qrCode;

  @HiveField(6)
  DateTime? heureArrivee;

  @HiveField(7)
  DateTime? heureDepart;

  @HiveField(8)
  bool enRetard;

  @HiveField(9)
  String lettreExplication;

  @HiveField(10)
  List<DateTime> arrivees;

  @HiveField(11)
  List<DateTime> departs;

  @HiveField(12)
  List<DateTime> retards;

  @HiveField(13)
  String? cheminLettreExplication;

  @HiveField(14)
  String? cheminDemandePermission;

  @HiveField(15)
  String? ajoutePar;

  @HiveField(16)
  bool isActive;

  @HiveField(17)
  DateTime? dateHeure;

  @HiveField(18)
  String email;

  @HiveField(19)
  String poste;

  @HiveField(20)
  String telephone;

  @HiveField(21)
  int retardsSemaine;

  @HiveField(22)
  int numeroSemaineDernierRetard;

  Employe({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.codePin,
    required this.qrCode,
    required this.email,
    required this.poste,
    required this.telephone,
    this.heureArrivee,
    this.heureDepart,
    this.enRetard = false,
    this.lettreExplication = '',
    this.cheminLettreExplication,
    this.cheminDemandePermission,
    List<DateTime>? arrivees,
    List<DateTime>? departs,
    List<DateTime>? retards,
    this.ajoutePar,
    this.isActive = true,
    this.dateHeure,
    this.retardsSemaine = 0,
    this.numeroSemaineDernierRetard = 0,
  })  : arrivees = arrivees ?? [],
        departs = departs ?? [],
        retards = retards ?? [];

  Employe copyWith({
    String? id,
    String? nom,
    String? prenom,
    DateTime? dateNaissance,
    String? codePin,
    String? qrCode,
    String? email,
    String? poste,
    String? telephone,
    DateTime? heureArrivee,
    DateTime? heureDepart,
    bool? enRetard,
    String? lettreExplication,
    List<DateTime>? arrivees,
    List<DateTime>? departs,
    List<DateTime>? retards,
    String? cheminLettreExplication,
    String? cheminDemandePermission,
    String? ajoutePar,
    bool? isActive,
    DateTime? dateHeure,
    int? retardsSemaine,
    int? numeroSemaineDernierRetard,
  }) {
    return Employe(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      codePin: codePin ?? this.codePin,
      qrCode: qrCode ?? this.qrCode,
      email: email ?? this.email,
      poste: poste ?? this.poste,
      telephone: telephone ?? this.telephone,
      heureArrivee: heureArrivee ?? this.heureArrivee,
      heureDepart: heureDepart ?? this.heureDepart,
      enRetard: enRetard ?? this.enRetard,
      lettreExplication: lettreExplication ?? this.lettreExplication,
      arrivees: arrivees ?? this.arrivees,
      departs: departs ?? this.departs,
      retards: retards ?? this.retards,
      cheminLettreExplication:
      cheminLettreExplication ?? this.cheminLettreExplication,
      cheminDemandePermission:
      cheminDemandePermission ?? this.cheminDemandePermission,
      ajoutePar: ajoutePar ?? this.ajoutePar,
      isActive: isActive ?? this.isActive,
      dateHeure: dateHeure ?? this.dateHeure,
      retardsSemaine: retardsSemaine ?? this.retardsSemaine,
      numeroSemaineDernierRetard:
      numeroSemaineDernierRetard ?? this.numeroSemaineDernierRetard,
    );
  }
}
