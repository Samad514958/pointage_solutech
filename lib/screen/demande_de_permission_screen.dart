import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../model/employe.dart';
import 'package:flutter/material.dart';

class DemandePermissionScreen extends StatefulWidget {
  final Employe employe;

  const DemandePermissionScreen({super.key, required this.employe});

  @override
  State<DemandePermissionScreen> createState() => _DemandePermissionScreenState();
}

class _DemandePermissionScreenState extends State<DemandePermissionScreen> {
  final TextEditingController _contenuController = TextEditingController();

  void _genererPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Demande de permission", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text("Nom : ${widget.employe.nom} ${widget.employe.prenom}"),
            pw.Text("Date : ${DateTime.now().toLocal().toString().split(" ")[0]}"),
            pw.SizedBox(height: 20),
            pw.Text(_contenuController.text),
          ],
        ),
      ),
    );

    // Enregistrement dans le stockage local
    final directory = await getApplicationDocumentsDirectory();
    final String fileName = 'permission_${widget.employe.nom}_${widget.employe.prenom}_${DateTime.now().toLocal().toString().split(" ")[0]}.pdf';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    // Sauvegarder le chemin dans l'objet employé
    widget.employe.cheminDemandePermission = filePath;
    await widget.employe.save();

    // Affichage ou impression après enregistrement
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Demande enregistrée sous : $fileName")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Demande de permission"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Rédigez votre demande de permission :"),
            const SizedBox(height: 10),
            TextField(
              controller: _contenuController,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: "Motif de la demande, période concernée, etc.",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _genererPDF,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("Enregistrer et exporter en PDF"),
            ),
          ],
        ),
      ),
    );
  }
}
