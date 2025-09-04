import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pointage_solutech/model/employe.dart';
import 'package:pointage_solutech/model/pointage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive/hive.dart';

class FeuillePresenceGenerator {
  static Future<File> generatePdfPresence() async {
    final pdf = pw.Document();
    final boxEmployes = Hive.box<Employe>('employes');
    final boxPointages = Hive.box<Pointage>('pointages');

    final List<Employe> employes = boxEmployes.values.toList();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Feuille de présence hebdomadaire',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            context: context,
            headers: [
              'Nom',
              'Prénom',
              'Jour',
              'Heure d\'arrivée',
              'Heure de départ',
              'Statut'
            ],
            data: employes.expand((employe) {
              final pointages = boxPointages.values
                  .where((p) => p.employeId == employe.id)
                  .toList();

              return pointages.map((p) {
                return [
                  employe.nom,
                  employe.prenom,
                  '${p.dateHeure.day}/${p.dateHeure.month}/${p.dateHeure.year}',
                  p.dateHeure.toString().split(' ').last ?? '---',
                  p.heureDepart?.toString().split(' ').last ?? '---',
                  p.enRetard ? 'en retard' : 'à l\'heure',
                ];
              }).toList();
            }).toList(),
          ),
        ],
      ),
    );

    final outputDir = await getApplicationDocumentsDirectory();
    final file = File('${outputDir.path}/feuille_presence.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
