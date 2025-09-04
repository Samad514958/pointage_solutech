import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';

class RetardResumeScreen extends StatelessWidget {
  final List<Employe> employes;

  const RetardResumeScreen({super.key, required this.employes});

  @override
  Widget build(BuildContext context) {
    final Box<Pointage> pointageBox = Hive.box<Pointage>('pointages');

    final now = DateTime.now();
    final lundi = now.subtract(Duration(days: now.weekday - 1));
    final dimanche = lundi.add(const Duration(days: 6));

    // Map avec le nombre de retards par employé cette semaine
    final Map<String, int> retardsParEmploye = {};

    for (var pointage in pointageBox.values) {
      if (pointage.enRetard &&
          pointage.dateHeure.isAfter(lundi) &&
          pointage.dateHeure.isBefore(dimanche.add(const Duration(days:1)))) {
        retardsParEmploye.update(pointage.employeId, (value) => value + 1, ifAbsent: () => 1);
      }
    }

    // Tous les employés avec leur nombre de retards (même 0)
    final List<MapEntry<Employe, int>> tousEmployesAvecRetards = employes.map((e) {
      final nbRetards = retardsParEmploye[e.id] ?? 0;
      return MapEntry(e, nbRetards);
    }).toList();

    // Ceux qui ont 3 retards ou plus
    final employesAvec3Retards = tousEmployesAvecRetards.where((entry) => entry.value >= 3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Résumé des retards RH"),
        backgroundColor: Colors.red,
      ),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          const Text(
            "Tous les employés et leurs retards cette semaine :",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 10),
          ...tousEmployesAvecRetards.map((entry) {
            final employe = entry.key;
            final nbRetards = entry.value;
            return ListTile(
              title: Text("${employe.nom} ${employe.prenom}"),
              subtitle: Text("Retard de la semaine : $nbRetards"),
              leading: Icon(
                nbRetards > 0 ? Icons.warning_amber_rounded : Icons.check_circle,
                color: nbRetards > 0 ? Colors.orange : Colors.green,
              ),
            );
          }),

          const Divider(height: 40, thickness: 2),

          const Text(
            "Employés avec 3 retards ou plus cette semaine :",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red),
          ),
          const SizedBox(height: 10),
          if (employesAvec3Retards.isEmpty)
            const Text("Aucun employé n'a atteint 3 retards cette semaine."),
          ...employesAvec3Retards.map((entry) {
            final employe = entry.key;
            final nbRetards = entry.value;
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              color: Colors.red[50],
              child: ListTile(
                title: Text("${employe.nom} ${employe.prenom}"),
                subtitle: Text("Retards cette semaine : $nbRetards"),
                trailing: const Icon(Icons.warning, color: Colors.red),
              ),
            );
          }),
        ],
      ),
    );
  }
}
