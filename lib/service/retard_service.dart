import '../model/employe.dart';

bool estEnRetard(DateTime arrivee) {
  final heureLimite = DateTime(arrivee.year, arrivee.month, arrivee.day, 7, 30);
  return arrivee.isAfter(heureLimite);
}

bool aTroisRetardsCetteSemaine(Employe employe) {
  final now = DateTime.now();
  final debutSemaine = now.subtract(Duration(days: now.weekday - 1)); // lundi
  final finSemaine = debutSemaine.add(const Duration(days: 6)); // dimanche

  int retardCount = employe.arrivees.where((r) =>
  r.isAfter(debutSemaine) &&
      r.isBefore(finSemaine) &&
      estEnRetard(r)
  ).length;

  return retardCount >= 3;
}

