import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';
import 'package:fl_chart/fl_chart.dart';

class StatistiqueScreen extends StatefulWidget {
  const StatistiqueScreen({super.key});

  @override
  State<StatistiqueScreen> createState() => _StatistiqueScreenState();
}

class _StatistiqueScreenState extends State<StatistiqueScreen> {
  String filtre = 'Toutes';

  List<Pointage> _filtrerPointages(List<Pointage> pointages) {
    final now = DateTime.now();
    if (filtre == 'Semaine') {
      final lundi = now.subtract(Duration(days: now.weekday - 1));
      final dimanche = lundi.add(const Duration(days: 6));
      return pointages
          .where((p) =>
      p.dateHeure.isAfter(lundi) && p.dateHeure.isBefore(dimanche))
          .toList();
    } else if (filtre == 'Mois') {
      return pointages
          .where((p) => p.dateHeure.month == now.month && p.dateHeure.year == now.year)
          .toList();
    } else {
      return pointages;
    }
  }

  @override
  Widget build(BuildContext context) {
    final employes = Hive.box<Employe>('employes').values.toList();
    final pointages =
    _filtrerPointages(Hive.box<Pointage>('pointages').values.toList());
    final totalEmployes = employes.length;
    final totalPointages = pointages.length;
    final totalRetards = pointages.where((p) => p.enRetard).length;
    final moyenneHeureArrivee = pointages
        .map((e) => e.dateHeure.hour)
        .fold(0, (a, b) => a + b) /
        (pointages.isNotEmpty ? pointages.length : 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques Globales'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: filtre,
              items: const [
                DropdownMenuItem(value: 'Toutes', child: Text('Toutes')),
                DropdownMenuItem(value: 'Semaine', child: Text('Cette semaine')),
                DropdownMenuItem(value: 'Mois', child: Text('Ce mois')),
              ],
              onChanged: (val) => setState(() => filtre = val!),
            ),
            Expanded(
              flex: 2,
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
                children: [
                  StatistiqueCard(
                    titre: 'Employés enregistrés',
                    valeur: totalEmployes.toString(),
                    icone: Icons.people,
                    couleur: Colors.teal,
                  ),
                  StatistiqueCard(
                    titre: 'Total des pointages',
                    valeur: totalPointages.toString(),
                    icone: Icons.how_to_reg,
                    couleur: Colors.indigo,
                  ),
                  StatistiqueCard(
                    titre: 'Retards cumulés',
                    valeur: totalRetards.toString(),
                    icone: Icons.access_time_filled,
                    couleur: Colors.redAccent,
                  ),
                  StatistiqueCard(
                    titre: 'Heure moyenne arrivée',
                    valeur: '${moyenneHeureArrivee.toStringAsFixed(2)}h',
                    icone: Icons.timelapse,
                    couleur: Colors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              flex: 2,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sectionsSpace: 4,
                  sections: [
                    PieChartSectionData(
                      color: Colors.teal,
                      value: totalEmployes.toDouble(),
                      title: 'Employés',
                      radius: 60,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.indigo,
                      value: totalPointages.toDouble(),
                      title: 'Pointages',
                      radius: 60,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.redAccent,
                      value: totalRetards.toDouble(),
                      title: 'Retards',
                      radius: 60,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                swapAnimationDuration: const Duration(milliseconds: 800),
                swapAnimationCurve: Curves.easeInOut,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class StatistiqueCard extends StatelessWidget {
  final String titre;
  final String valeur;
  final IconData icone;
  final Color couleur;

  const StatistiqueCard({
    super.key,
    required this.titre,
    required this.valeur,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: couleur,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 32, color: Colors.white),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                titre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class StatData {
  final String label;
  final int valeur;
  StatData(this.label, this.valeur);
}
