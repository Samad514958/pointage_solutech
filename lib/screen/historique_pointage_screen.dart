import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import '../model/employe.dart';
import '../model/pointage.dart';

class HistoriquePointageScreen extends StatefulWidget {
  final Employe employe;

  const HistoriquePointageScreen({super.key, required this.employe});

  @override
  State<HistoriquePointageScreen> createState() => _HistoriquePointageScreenState();
}

class _HistoriquePointageScreenState extends State<HistoriquePointageScreen> {
  late Box<Employe> employeBox;
  late Box<Pointage> pointageBox;

  @override
  void initState() {
    super.initState();
    employeBox = Hive.box<Employe>('employes');
    pointageBox = Hive.box<Pointage>('pointages');
  }

  void ouvrirFichierPdf(String chemin) async {
    final result = await OpenFile.open(chemin);
    if (result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Impossible d’ouvrir le fichier : $chemin")),
      );
    }
  }

  Widget _debugInfo() {
    final nbEmployes = employeBox.length;
    final nbPointages = pointageBox.length;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        "Employés = $nbEmployes, Pointages = $nbPointages",
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Historique de pointage"),
        backgroundColor: Colors.red,
      ),
      body: Column(
        children: [
          _debugInfo(),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: pointageBox.listenable(),
              builder: (context, Box<Pointage> box, _) {
                if (box.isEmpty) {
                  return const Center(child: Text("Aucun pointage enregistré."));
                }

                // Affiche les pointages dans la console (debug)
                for (var pointage in box.values) {
                  print("Pointage employeId: ${pointage.employeId}");
                }

                // Regrouper les pointages par employé
                Map<String, List<Pointage>> pointagesParEmploye = {};
                for (var pointage in box.values) {
                  pointagesParEmploye.putIfAbsent(pointage.employeId, () => []).add(pointage);
                }

                return ListView(
                  children: pointagesParEmploye.entries.map((entry) {
                    final employeId = entry.key;
                    final pointages = entry.value;

                    // Recherche l'employé via la propriété 'id' car la clé Hive pourrait être différente
                    final Employe? employe = employeBox.values.cast<Employe?>().firstWhere(
                          (e) => e != null && e.id == employeId,
                      orElse: () {
                        print("Employé avec id $employeId NON trouvé");
                        return null;
                      },
                    );
                    if (employe == null) return const SizedBox();

                    print("Employé trouvé : ${employe.nom} ${employe.prenom}");

                    // Regrouper les pointages par date
                    Map<String, List<Pointage>> pointagesParDate = {};
                    for (var p in pointages) {
                      final date = DateFormat('dd-MM-yyyy').format(p.dateHeure);
                      pointagesParDate.putIfAbsent(date, () => []).add(p);
                    }

                    return ExpansionTile(
                      title: Text("${employe.nom} ${employe.prenom}"),
                      children: pointagesParDate.entries.map((dateEntry) {
                        final date = dateEntry.key;
                        final points = dateEntry.value;

                        points.sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

                        final heureArrivee = points.first.dateHeure;
                        final autresPointages = points
                            .where((p) => p.dateHeure != heureArrivee && p.dateHeure.hour < 18)
                            .map((p) => DateFormat.Hm().format(p.dateHeure))
                            .toList();

                        final pointagesDepart = points.where(
                              (p) => p.dateHeure.hour >= 18 && p.dateHeure.hour <= 21,
                        );

                        final heureDepart = pointagesDepart.isNotEmpty
                            ? pointagesDepart.last.dateHeure
                            : null;

                        final estEnRetard = heureArrivee.hour > 7 ||
                            (heureArrivee.hour == 7 && heureArrivee.minute > 30);

                        // Dernier pointage du jour pour récupérer fichiers (optionnel)
                        final dernierPointage = points.last;

                        return ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("📅 Date : $date"),
                              Text("🕒 Heure d’arrivée : ${DateFormat.Hm().format(heureArrivee)}"
                                  "${estEnRetard ? " (Retard)" : ""}"),
                              Text("Statut : ${estEnRetard ? "En retard" : "À l'heure"}"),
                              if (autresPointages.isNotEmpty)
                                Text("🔁 Autres pointages : ${autresPointages.join(', ')}"),
                              Text(
                                  "🚪 Heure de départ : ${heureDepart != null ? DateFormat.Hm().format(heureDepart) : "Pas encore parti"}"),
                              const SizedBox(height: 6),

                              if (employe.cheminLettreExplication != null)
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      ouvrirFichierPdf(employe.cheminLettreExplication!),
                                  icon: const Icon(Icons.picture_as_pdf),
                                  label: const Text("Lettre d’explication"),
                                ),

                              if (employe.cheminDemandePermission != null)
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      ouvrirFichierPdf(employe.cheminDemandePermission!),
                                  icon: const Icon(Icons.picture_as_pdf),
                                  label: const Text("Demande de permission"),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
