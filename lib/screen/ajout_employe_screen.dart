import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:hive/hive.dart';
import 'package:flutter/services.dart';
import '../model/employe.dart';
import 'dart:math';

class AjoutEmployeScreen extends StatefulWidget {
  const AjoutEmployeScreen({super.key});

  @override
  State<AjoutEmployeScreen> createState() => _AjoutEmployeScreenState();
}

class _AjoutEmployeScreenState extends State<AjoutEmployeScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _dateNaissanceController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _posteController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();

  String _qrData = "";
  String _codePin = "";
  int _idAuto = 0;


  final List<String> indicatifs = [
    "+228", // Togo
    "+233", // Ghana
    "+229", // Bénin
    "+221", // Sénégal
    "+241", // Gabon
    "+234", // Nigeria
    "+33", // France
    "+1", // USA & Canada
    "+32", // Belgique
    "+27", // Afrique du Sud
  ];

  String _indicatifSelectionne = "+228";

  @override
  void initState() {
    super.initState();
    _initialiserID();
  }

  Future<void> _initialiserID() async {
    final box = Hive.box<Employe>('employes');
    setState(() {
      _idAuto = box.length + 1;
    });
  }

  String _genererCodePin() {
    final random = Random();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }

  String _genererQRData() {
    return "ID:$_idAuto;"
        "Nom:${_nomController.text.trim()};"
        "Prénom:${_prenomController.text.trim()};"
        "DateNaissance:${_dateNaissanceController.text.trim()};"
        "Email:${_emailController.text.trim()};"
        "Poste:${_posteController.text.trim()};"
        "Téléphone:${_telephoneController.text.trim()}";
  }


  void _copierTexte(String texte, String label) {
    Clipboard.setData(ClipboardData(text: texte));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copié dans le presse-papier')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un employé"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [


              _buildTextField(
                "Nom",
                _nomController,
                onChanged: (val) {
                  _nomController.value = TextEditingValue(
                    text: val.toUpperCase(),
                    selection: _nomController.selection,
                  );
                },
              ),
              _buildTextField("Prénom", _prenomController),
              _buildTextField("Email", _emailController,
                  keyboardType: TextInputType.emailAddress),
              _buildTextField("Poste", _posteController),
              _buildDatePickerField(context),

              const SizedBox(height: 12),


              Row(
                children: [
                  DropdownButton<String>(
                    value: _indicatifSelectionne,
                    onChanged: (String? newValue) {
                      setState(() {
                        _indicatifSelectionne = newValue!;
                      });
                    },
                    items: indicatifs
                        .map<DropdownMenuItem<String>>(
                          (code) =>
                          DropdownMenuItem<String>(
                            value: code,
                            child: Text(code),
                          ),
                    )
                        .toList(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _telephoneController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: "Numéro de téléphone",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                      value == null || value.isEmpty ? "Champ requis" : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.lock),
                label: const Text("Générer le Code PIN"),
                onPressed: () {
                  setState(() {
                    _codePin = _genererCodePin();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Code PIN généré avec succès")),
                  );
                },
              ),

              if (_codePin.isNotEmpty)
                ElevatedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text("Copier le Code PIN"),
                  onPressed: () => _copierTexte(_codePin, "Code PIN"),
                ),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.qr_code),
                label: const Text("Générer QR Code"),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    setState(() {
                      _qrData = _genererQRData();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("QR Code généré avec succès")),
                    );
                  }
                },
              ),

              if (_qrData.isNotEmpty) ...[
                const SizedBox(height: 10),
                Center(
                  child: QrImageView(
                    data: _qrData,
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => _copierTexte(_qrData, "QR Code"),
                  icon: const Icon(Icons.copy),
                  label: const Text("Copier QR Code texte"),
                ),
              ],

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() &&
                      _qrData.isNotEmpty &&
                      _codePin.isNotEmpty) {
                    try {
                      final dateNaissance = DateFormat('dd/MM/yyyy').parse(
                        _dateNaissanceController.text.trim(),
                      );

                      final box = Hive.box<Employe>('employes');

                      final nouvelEmploye = Employe(
                        id: _idAuto.toString(),
                        nom: _nomController.text.trim(),
                        prenom: _prenomController.text.trim(),
                        dateNaissance: dateNaissance,
                        email: _emailController.text.trim(),
                        poste: _posteController.text.trim(),
                        telephone: _telephoneController.text.trim(),
                        codePin: _codePin,
                        qrCode: _qrData,
                      );

                      await box.add(nouvelEmploye);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("Employé enregistré avec succès")),
                      );

                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Erreur : $e")),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(
                          "Veuillez générer le PIN et le QR Code avant d’enregistrer")),
                    );
                  }
                },
                child: const Text("Enregistrer l'employé"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        void Function(String)? onChanged,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: onChanged,
        validator: (value) =>
        value == null || value.isEmpty ? "Champ requis" : null,
      ),
    );
  }

  Widget _buildDatePickerField(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        DateTime now = DateTime.now();

        DateTime initialDate;
        if (_dateNaissanceController.text.isEmpty) {
          initialDate = now;
        } else {
          try {
            initialDate =
                DateFormat('dd/MM/yyyy').parse(_dateNaissanceController.text);
          } catch (e) {
            initialDate = now; // fallback si parsing échoue
          }
        }

        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(1950),
          lastDate: now,
          locale: const Locale("fr", "FR"),
          helpText: "Sélectionnez la date de naissance",
          cancelText: "Annuler",
          confirmText: "OK",
        );

        if (picked != null) {
          _dateNaissanceController.text =
              DateFormat('dd/MM/yyyy').format(picked);
        }
      },
      child: AbsorbPointer(
        child: _buildTextField("Date de naissance", _dateNaissanceController),
      ),
    );
  }
}

