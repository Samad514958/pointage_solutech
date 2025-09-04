import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';
import 'package:hive/hive.dart';
import 'package:collection/collection.dart';
import 'lettre_explication_screen.dart';
import 'demande_de_permission_screen.dart';
import 'package:pointage_solutech/screen/pin_code_screen.dart';

class EmpreinteScreen extends StatefulWidget {
  const EmpreinteScreen({super.key});

  @override
  State<EmpreinteScreen> createState() => _EmpreinteScreenState();
}

class _EmpreinteScreenState extends State<EmpreinteScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  Employe? employeAuthentifie;

  // Fonction pour obtenir le numéro de semaine de l'année
  int numeroSemaine(DateTime date) {
    final premierJanvier = DateTime(date.year, 1, 1);
    final joursEcoules = date.difference(premierJanvier).inDays;
    return ((joursEcoules + premierJanvier.weekday) / 7).ceil();
  }

  // Fonction pour compter le nombre de retards dans la semaine en cours
  int nombreRetardsCetteSemaine(Employe employe) {
    final now = DateTime.now();
    final debutSemaine = now.subtract(Duration(days: now.weekday - 1)); // lundi

    final pointagesSemaine = Hive.box<Pointage>('pointages').values.where((p) =>
    p.employeId == employe.id && p.dateHeure.isAfter(debutSemaine)
    ).toList();

    Map<String, List<Pointage>> pointagesParDate = {};
    for (var p in pointagesSemaine) {
      final dateKey = p.dateHeure.toIso8601String().substring(0, 10);
      pointagesParDate.putIfAbsent(dateKey, () => []).add(p);
    }

    int retards = 0;
    for (var entry in pointagesParDate.entries) {
      entry.value.sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
      final premierPointage = entry.value.first;
      final heureArrivee = premierPointage.dateHeure;

      final estEnRetard = heureArrivee.hour > 7 || (heureArrivee.hour == 7 && heureArrivee.minute > 30);
      if (estEnRetard) retards++;
    }

    return retards;
  }

  Future<void> _authentifierAvecEmpreinte() async {
    try {
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      bool isDeviceSupported = await auth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        _showDialog(
          "Information : ",
          "Fonctionnalité en cours !",
          onPinPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PinCodeScreen()),
            );
          },
        );
        return;
      }

      final estAuth = await auth.authenticate(
        localizedReason: 'Veuillez vous authentifier avec votre empreinte',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (!estAuth || !mounted) return;

      final box = Hive.box<Employe>('employes');
      final pointageBox = Hive.box<Pointage>('pointages');
      final maintenant = DateTime.now();

      final employe = box.values.firstWhereOrNull((e) => e.nom.isNotEmpty);

      if (!mounted) return;

      if (employe != null) {
        int semaineActuelle = numeroSemaine(maintenant);

        // Initialiser les champs s'ils sont null
        employe.retardsSemaine ??= 0;
        employe.numeroSemaineDernierRetard ??= semaineActuelle;

        // Réinitialiser si nouvelle semaine
        if (employe.numeroSemaineDernierRetard != semaineActuelle) {
          employe.retardsSemaine = 0;
          employe.numeroSemaineDernierRetard = semaineActuelle;
        }

        final limite = DateTime(maintenant.year, maintenant.month, maintenant.day, 7, 30);
        final estEnRetard = maintenant.isAfter(limite);

        employe.heureArrivee = maintenant;
        employe.enRetard = estEnRetard;
        employe.arrivees.add(maintenant);

        // Incrémenter le compteur si en retard
        if (estEnRetard) {
          employe.retardsSemaine++;
        }

        await employe.save();

        final nouveauPointage = Pointage(
          employeId: employe.id,
          dateHeure: maintenant,
          enRetard: estEnRetard,
        );
        await pointageBox.add(nouveauPointage);

        employeAuthentifie = employe;

        // Vérifie si on atteint 3 retards dans la semaine et gère la lettre d’explication
        if (employe.retardsSemaine >= 3 &&
            employe.numeroSemaineDernierRetard == semaineActuelle &&
            (employe.lettreExplication.isEmpty ||
                employe.numeroSemaineDernierRetard != semaineActuelle)) {

          // Afficher le message d’avertissement
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Vous avez cumulé 3 retards dans la semaine, rédigez votre lettre d'explication"),
            ),
          );

          // Marquer la semaine comme traitée
          employe.numeroSemaineDernierRetard = semaineActuelle;
          await employe.save();

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LettreExplicationScreen(employe: employe),
            ),
          );
        } else {
          _showDialog("Bienvenue ${employe.nom} !", "Heure d'arrivée enregistrée.");
        }
      } else {
        _showDialog("Erreur", "Aucun employé reconnu.");
      }
    } catch (e) {
      if (!mounted) return;
      _showDialog("Erreur", "Authentification échouée : $e");
    }
  }

  // Méthode  pour proposer un bouton "Utiliser code PIN"
  void _showDialog(String titre, String message, {VoidCallback? onPinPressed}) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          if (onPinPressed != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onPinPressed();
              },
              child: const Text("Utiliser code PIN"),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void redigerDemandePermission() {
    if (employeAuthentifie != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DemandePermissionScreen(employe: employeAuthentifie!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord vous authentifier.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empreinte Digitale'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _authentifierAvecEmpreinte,
              icon: const Icon(Icons.fingerprint),
              label: const Text("Scanner l'empreinte"),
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
