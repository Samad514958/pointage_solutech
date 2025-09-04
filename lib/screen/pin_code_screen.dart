import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:collection/collection.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';
import 'package:pointage_solutech/screen/lettre_explication_screen.dart';
import 'package:pointage_solutech/screen/demande_de_permission_screen.dart';
import 'package:pointage_solutech/screen/rh_dashboard_screen.dart';
import 'package:pointage_solutech/screen/login_admin_screen.dart';
import 'package:pointage_solutech/screen/login_rh_screen.dart';

class PinCodeScreen extends StatefulWidget {
  const PinCodeScreen({super.key});

  @override
  State<PinCodeScreen> createState() => _PinCodeScreenState();
}

class _PinCodeScreenState extends State<PinCodeScreen> {
  final TextEditingController _pinController = TextEditingController();
  final Box<Employe> employeBox = Hive.box<Employe>('employes');
  final Box<Pointage> pointageBox = Hive.box<Pointage>('pointages');
  Employe? employeAuthentifie;

  // Fonction pour obtenir le numéro de semaine de l'année
  int numeroSemaine(DateTime date) {
    final premierJanvier = DateTime(date.year, 1, 1);
    final joursEcoules = date.difference(premierJanvier).inDays;
    return ((joursEcoules + premierJanvier.weekday) / 7).ceil();
  }

  void verifierPin() {
    String codeSaisi = _pinController.text;

    // 🔐 Cas spécial RH
    if (codeSaisi == 'RH123') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginRhScreen()),
      );
      return;
    }

    // 🔐 Cas spécial Admin
    if (codeSaisi == 'admin123') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginAdminScreen()),
      );
      return;
    }

    // 👤 Cas employé
    Employe? employe = employeBox.values.firstWhereOrNull(
          (e) => e.codePin == codeSaisi,
    );

    if (employe != null) {
      DateTime maintenant = DateTime.now();
      int semaineActuelle = numeroSemaine(maintenant);

      // 🔹 Initialiser compteur de retards si jamais c'est null
      employe.retardsSemaine ??= 0;
      employe.numeroSemaineDernierRetard ??= semaineActuelle;

// 🔹 Réinitialiser si on est dans une nouvelle semaine
      if (employe.numeroSemaineDernierRetard != semaineActuelle) {
        employe.retardsSemaine = 0;
        employe.numeroSemaineDernierRetard = semaineActuelle;
      }

// Vérifier si l'employé est en retard
      final estEnRetard = maintenant.isAfter(
        DateTime(maintenant.year, maintenant.month, maintenant.day, 7, 30),
      );

// Ajouter un pointage
      final nouveauPointage = Pointage(
        employeId: employe.id,
        dateHeure: maintenant,
        enRetard: estEnRetard,
      );

      pointageBox.add(nouveauPointage);

// Mettre à jour les infos de l'employé
      employe.heureArrivee = maintenant;
      employe.enRetard = estEnRetard;

// 🔹 Incrémenter le compteur si en retard
      if (estEnRetard) {
        employe.retardsSemaine++;
        employe.numeroSemaineDernierRetard = semaineActuelle;
      }

      employe.save();
      employeAuthentifie = employe;

// 🔹 Vérifie si on atteint 3 retards dans la semaine courante

      if (employe.retardsSemaine >= 3 &&
          employe.numeroSemaineDernierRetard == semaineActuelle &&
          employe.lettreExplication.isEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(
              "Vous avez cumulé 3 retards cette semaine, veuillez rédiger votre lettre d'explication."
          )),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LettreExplicationScreen(employe: employe),
          ),
        );

    } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Bienvenue ${employe.nom} ${employe.prenom}")),
        );
      }
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Code PIN invalide"),
          content: const Text("Aucun employé ne correspond à ce code PIN."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
    }
  }

  void redigerDemandePermission() {
    if (employeAuthentifie != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              DemandePermissionScreen(employe: employeAuthentifie!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord valider un code PIN.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: const Text("Entrée par code PIN"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Veuillez entrer votre code PIN :"),
            const SizedBox(height: 12),
            TextField(
              controller: _pinController,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: verifierPin,
              child: const Text("Valider"),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: redigerDemandePermission,
              icon: const Icon(Icons.edit_document),
              label: const Text("Faire une demande de permission"),
            ),
          ],
        ),
      ),
    );
  }
}
