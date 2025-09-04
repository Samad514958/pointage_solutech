import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/screen/ajout_employe_screen.dart';
import 'package:pointage_solutech/screen/employe_liste_screen.dart';
import 'package:pointage_solutech/screen/retard_resume_screen.dart';
import 'package:pointage_solutech/screen/historique_pointage_screen.dart';
import 'package:pointage_solutech/service/feuille_presence_generator.dart';
import 'package:pointage_solutech/screen/statistique_screen.dart';
import 'package:open_file/open_file.dart';
import 'historique_employe_liste_screen.dart';
import 'parametres_heures_screen.dart';

class RhDashboardScreen extends StatelessWidget {
  const RhDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final employes = Hive.box<Employe>('employes').values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord RH'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildDashboardButton(
              context,
              title: 'Ajouter un employé',
              icon: Icons.person_add,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AjoutEmployeScreen()),
                );
              },
            ),
            _buildDashboardButton(
              context,
              title: 'Liste des employés',
              icon: Icons.people,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmployeListeScreen()),
                );
              },
            ),
            _buildDashboardButton(
              context,
              title: 'Résumé des retards',
              icon: Icons.access_time_filled,
              color: Colors.redAccent,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RetardResumeScreen(employes: employes),
                  ),
                );
              },
            ),
            _buildDashboardButton(
              context,
              title: 'Historique de pointage',
              icon: Icons.history,
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) =>  const HistoriqueEmployeListeScreen()),
                );
              },
            ),
            _buildDashboardButton(
              context,
              title: 'Feuille de présence',
              icon: Icons.picture_as_pdf,
              color: Colors.deepPurple,
              onTap: () async {
                final file = await FeuillePresenceGenerator.generatePdfPresence();
                await OpenFile.open(file.path);
              },
            ),
            _buildDashboardButton(
              context,
              title: 'Statistiques',
              icon: Icons.bar_chart,
              color: Colors.indigo,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StatistiqueScreen()),
                );
              },
            ),

            _buildDashboardButton(
              context,
              title: 'Définir les heures',
              icon: Icons.access_time,
              color: Colors.teal[700]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ParametresHeuresScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardButton(BuildContext context,
      {required String title,
        required IconData icon,
        required Color color,
        required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
