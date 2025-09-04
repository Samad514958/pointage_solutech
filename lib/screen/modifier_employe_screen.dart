import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../model/employe.dart';
import 'package:intl/intl.dart';

class ModifierEmployeScreen extends StatefulWidget {
  final int index;
  final Employe employe;

  const ModifierEmployeScreen({
    super.key,
    required this.index,
    required this.employe,
  });

  @override
  State<ModifierEmployeScreen> createState() => _ModifierEmployeScreenState();
}

class _ModifierEmployeScreenState extends State<ModifierEmployeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  DateTime? _dateNaissance;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.employe.nom);
    _prenomController = TextEditingController(text: widget.employe.prenom);
    _dateNaissance = widget.employe.dateNaissance;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    super.dispose();
  }

  Future<void> _enregistrerModification() async {
    if (_formKey.currentState!.validate() && _dateNaissance != null) {
      final box = Hive.box<Employe>('employes');
      final employeModifie = widget.employe.copyWith(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        dateNaissance: _dateNaissance!,
      );

      await box.putAt(widget.index, employeModifie);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employé modifié avec succès')),
      );

      Navigator.pop(context); // Revenir à l’écran précédent
    }
  }

  Future<void> _choisirDateNaissance() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateNaissance ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier l\'employé'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez le nom' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez le prénom' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dateNaissance != null
                          ? 'Date de naissance : ${DateFormat('dd/MM/yyyy').format(_dateNaissance!)}'
                          : 'Sélectionner une date',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _choisirDateNaissance,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: _enregistrerModification,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
