import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../model/employe.dart';
import 'package:intl/intl.dart';


class ProfilEmployeScreen extends StatefulWidget {
  final int index;

  const ProfilEmployeScreen({super.key, required this.index});

  @override
  State<ProfilEmployeScreen> createState() => _ProfilEmployeScreenState();
}

class _ProfilEmployeScreenState extends State<ProfilEmployeScreen> {
  late Employe employe;
  late Box<Employe> employeBox;
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    employeBox = Hive.box<Employe>('employes');
    employe = employeBox.getAt(widget.index)!;
  }

  void _toggleActivation() {
    setState(() {
      employe.isActive = !employe.isActive;
      employe.save();
    });
  }

  void _supprimerEmploye() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet employé ?'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              employeBox.deleteAt(widget.index);
              Navigator.pop(context); // Ferme le dialog
              Navigator.pop(context); // Retour à l’écran précédent
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label : ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de l\'employé'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _supprimerEmploye,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Nom', employe.nom),
            _buildInfoRow('Prénom', employe.prenom),
            _buildInfoRow('Email', employe.email),
            _buildInfoRow('Poste', employe.poste),
            _buildInfoRow('Telephone', employe.telephone),
            _buildInfoRow('Date de naissance', dateFormat.format(employe.dateNaissance)),
            _buildInfoRow('Statut', employe.isActive ? 'Actif' : 'Inactif'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _toggleActivation,
              icon: Icon(employe.isActive ? Icons.pause_circle : Icons.play_circle),
              label: Text(employe.isActive ? 'Désactiver' : 'Activer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: employe.isActive ? Colors.orange : Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
