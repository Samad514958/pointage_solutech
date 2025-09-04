import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../model/employe.dart';
import 'package:flutter/material.dart';

class LettreExplicationScreen extends StatefulWidget {
  final Employe employe;

  const LettreExplicationScreen({super.key, required this.employe});

  @override
  State<LettreExplicationScreen> createState() => _LettreExplicationScreenState();
}

class _LettreExplicationScreenState extends State<LettreExplicationScreen> {
  final TextEditingController _contenuController = TextEditingController();

  void _genererPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Lettre d'explication", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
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
    final String fileName = 'lettre_${widget.employe.nom}_${widget.employe.prenom}_${DateTime.now().toLocal().toString().split(" ")[0]}.pdf';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    // Sauvegarder le chemin dans l'objet employé
    widget.employe.cheminLettreExplication = filePath;
    await widget.employe.save();

    // Affichage ou impression après enregistrement
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Lettre enregistrée sous : $fileName")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lettre d'explication"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Rédigez votre lettre d'explication :"),
            const SizedBox(height: 10),
            TextField(
              controller: _contenuController,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: "Expliquez les raisons de vos retards...",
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
