import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../model/employe.dart';
import 'package:pointage_solutech/screen/historique_pointage_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';


class EmployeListeScreen extends StatefulWidget {
  const EmployeListeScreen({super.key});

  @override
  State<EmployeListeScreen> createState() => _EmployeListeScreenState();
}

class _EmployeListeScreenState extends State<EmployeListeScreen> {
  late Box<Employe> employeBox;
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    employeBox = Hive.box<Employe>('employes');
  }

  void copierTexte(String texte, String label) {
    Clipboard.setData(ClipboardData(text: texte));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copié dans le presse-papiers')),
    );
  }

  // Fonction pour capturer le QR code widget et sauvegarder en PNG avec nom unique
  Future<String?> captureAndSaveQrCode(GlobalKey key, String employeId) async {
    try {
      RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();

      final now = DateTime.now();
      final formattedDate =
          "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";

      final filename = "qr_code_employe_${employeId}_$formattedDate.png";
      final file = await File('${tempDir.path}/$filename').create();
      await file.writeAsBytes(pngBytes);
      return file.path;
    } catch (e) {
      debugPrint('Erreur capture QR Code: $e');
      return null;
    }
  }

  // Partage via WhatsApp (image + message)
  Future<void> partagerViaWhatsApp(
      String numero,
      String message,
      GlobalKey qrKey,
      String employeId,
      ) async {
    print('--- Début partage WhatsApp pour employé ID: $employeId ---');
    try {
      final imagePath = await captureAndSaveQrCode(qrKey, employeId);
      if (imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la capture du QR Code")),
        );
        print('Erreur : imagePath est null');
        return;
      }
      print('Image QR code capturée avec succès : $imagePath');

      await Share.shareXFiles(
        [XFile(imagePath)],
        text: message,
        subject: "Code PIN et QR Code",
      );
      print('Partage WhatsApp effectué avec succès');
    } catch (e, stack) {
      print('Erreur pendant le partage WhatsApp : $e');
      print(stack);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du partage : $e')),
      );
    }
    print('--- Fin partage WhatsApp ---');

  }

  // Partage via Gmail (image + message)
  Future<void> partagerViaGmail(
      String email,
      String subject,
      String body,
      GlobalKey qrKey,
      String employeId,
      ) async {
    print('--- Début partage Gmail pour employé ID: $employeId ---');
    try {
      final imagePath = await captureAndSaveQrCode(qrKey, employeId);
      if (imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la capture du QR Code")),
        );
        print('Erreur : imagePath est null');
        return;
      }
      print('Image QR code capturée avec succès : $imagePath');

      await Share.shareXFiles(
        [XFile(imagePath)],
        text: body,
        subject: subject,
      );
      print('Partage Gmail effectué avec succès');
    } catch (e, stack) {
      print('Erreur pendant le partage Gmail : $e');
      print(stack);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du partage : $e')),
      );
    }
    print('--- Fin partage Gmail ---');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des Employés'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ValueListenableBuilder(
        valueListenable: employeBox.listenable(),
        builder: (context, Box<Employe> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('Aucun employé enregistré.'));
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final employe = box.getAt(index);
              if (employe == null) return const SizedBox();

              // Clé globale pour chaque QR Code widget
              final qrKey = GlobalKey();

              String numeroSansPlus = employe.telephone.startsWith('+')
                  ? employe.telephone.substring(1)
                  : employe.telephone;

              String messageWhatsApp =
                  "Bonjour ${employe.nom} ${employe.prenom}, voici votre code PIN : ${employe.codePin}.";

              String subjectEmail = "Votre code PIN";
              String bodyEmail = messageWhatsApp;

              return Card(
                margin: const EdgeInsets.all(8),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${employe.id} - ${employe.nom} ${employe.prenom}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Date de naissance : ${dateFormat.format(employe.dateNaissance)}'),
                      const SizedBox(height: 6),
                      Text('Email : ${employe.email}'),
                      Text('Poste : ${employe.poste}'),
                      Text('Téléphone : ${employe.telephone}'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.lock, size: 18),
                          const SizedBox(width: 6),
                          const Text("Code PIN : ***"),
                          const Spacer(),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text("Copier PIN"),
                            onPressed: () {
                              copierTexte(employe.codePin, "Code PIN");
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (employe.qrCode.isNotEmpty)
                        Center(
                          child: RepaintBoundary(
                            key: qrKey,
                            child: QrImageView(
                              data: employe.qrCode,
                              version: QrVersions.auto,
                              size: 100.0,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.qr_code, size: 16),
                          label: const Text("Copier QR"),
                          onPressed: () {
                            copierTexte(employe.qrCode, "QR Code");
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.chat),
                            label: const Text("Envoyer via WhatsApp"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                            ),
                            onPressed: () {
                              partagerViaWhatsApp(numeroSansPlus, messageWhatsApp, qrKey, employe.id);
                            },
                          ),
                          const SizedBox(height: 12),  // espace entre les deux boutons
                          ElevatedButton.icon(
                            icon: const Icon(Icons.email),
                            label: const Text("Envoyer via Gmail"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[700],
                            ),
                            onPressed: () {
                              partagerViaGmail(employe.email, subjectEmail, bodyEmail, qrKey, employe.id);
                            },
                          ),
                        ],
                      ),

                      const Divider(),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.history),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HistoriquePointageScreen(employe: employe),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}