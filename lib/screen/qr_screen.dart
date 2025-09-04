import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:collection/collection.dart';
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'lettre_explication_screen.dart';
import 'demande_de_permission_screen.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String scannedCode = '';
  bool codeTraite = false;
  Employe? employeAuthentifie;

  // Fonction pour obtenir le numéro de semaine de l'année
  int numeroSemaine(DateTime date) {
    final premierJanvier = DateTime(date.year, 1, 1);
    final joursEcoules = date.difference(premierJanvier).inDays;
    return ((joursEcoules + premierJanvier.weekday) / 7).ceil();
  }

  @override
  void initState() {
    super.initState();
    _demanderPermissionCamera();
  }

  Future<void> _demanderPermissionCamera() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      await Permission.camera.request();
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    controller?.pauseCamera();
    controller?.resumeCamera();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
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

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) async {
      if (codeTraite) return;

      scannedCode = scanData.code ?? '';
      if (scannedCode.isEmpty) return;

      final box = Hive.box<Employe>('employes');
      final pointageBox = Hive.box<Pointage>('pointages');

      Employe? employeTrouve = box.values.firstWhereOrNull(
            (e) => e.qrCode == scannedCode,
      );

      if (employeTrouve == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employé non trouvé avec ce QR Code.")),
        );
        return;
      }

      DateTime now = DateTime.now();
      int semaineActuelle = numeroSemaine(now);

      // Initialiser les champs s'ils sont null
      employeTrouve.retardsSemaine ??= 0;
      employeTrouve.numeroSemaineDernierRetard ??= semaineActuelle;

      // Réinitialiser si nouvelle semaine
      if (employeTrouve.numeroSemaineDernierRetard != semaineActuelle) {
        employeTrouve.retardsSemaine = 0;
        employeTrouve.numeroSemaineDernierRetard = semaineActuelle;
      }

      bool estEnRetard = now.isAfter(DateTime(now.year, now.month, now.day, 7, 30));

      employeTrouve.heureArrivee = now;
      employeTrouve.enRetard = estEnRetard;

      // Incrémenter le compteur si en retard
      if (estEnRetard) {
        employeTrouve.retardsSemaine++;
      }

      await employeTrouve.save();

      pointageBox.add(Pointage(
        employeId: employeTrouve.id,
        dateHeure: now,
        enRetard: estEnRetard,
      ));

      employeAuthentifie = employeTrouve;
      codeTraite = true;

      if (!mounted) return;

      // Vérifie si on atteint 3 retards dans la semaine
      if (employeTrouve.retardsSemaine >= 3 &&
          employeTrouve.numeroSemaineDernierRetard == semaineActuelle &&
          (employeTrouve.lettreExplication.isEmpty ||
              employeTrouve.numeroSemaineDernierRetard != semaineActuelle)) {
        // Marquer la semaine comme traitée
        employeTrouve.numeroSemaineDernierRetard = semaineActuelle;
        await employeTrouve.save();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Vous avez cumulé 3 retards dans la semaine, rédigez votre lettre d'explication"),
          ),
        );


        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LettreExplicationScreen(employe: employeTrouve),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Bienvenue ${employeTrouve.nom} ${employeTrouve.prenom}")),
        );
      }
    });
  }

  void _redigerDemandePermission() {
    if (employeAuthentifie != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DemandePermissionScreen(employe: employeAuthentifie!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord scanner votre QR Code.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner QR Code'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _redigerDemandePermission,
            icon: const Icon(Icons.edit_document),
            label: const Text("Faire une demande de permission"),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
