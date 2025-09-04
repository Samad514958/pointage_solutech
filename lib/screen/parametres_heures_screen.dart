import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ParametresHeuresScreen extends StatefulWidget {
  const ParametresHeuresScreen({super.key});

  @override
  State<ParametresHeuresScreen> createState() => _ParametresHeuresScreenState();
}

class _ParametresHeuresScreenState extends State<ParametresHeuresScreen> {
  TimeOfDay? heureArrivee;
  TimeOfDay? heureDepart;

  late Box settingsBox;

  @override
  void initState() {
    super.initState();
    settingsBox = Hive.box('settings');
    _chargerHeures();
  }

  void _chargerHeures() {
    final arriveeStr = settingsBox.get('heureArrivee', defaultValue: '07:30');
    final departStr = settingsBox.get('heureDepart', defaultValue: '18:00');

    setState(() {
      heureArrivee = _parseTimeOfDay(arriveeStr);
      heureDepart = _parseTimeOfDay(departStr);
    });
  }

  TimeOfDay _parseTimeOfDay(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _selectHeureArrivee() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: heureArrivee ?? const TimeOfDay(hour: 7, minute: 30),
    );
    if (picked != null) {
      setState(() {
        heureArrivee = picked;
      });
    }
  }

  Future<void> _selectHeureDepart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: heureDepart ?? const TimeOfDay(hour: 18, minute: 00),
    );
    if (picked != null) {
      setState(() {
        heureDepart = picked;
      });
    }
  }

  void _enregistrerHeures() {
    if (heureArrivee != null && heureDepart != null) {
      settingsBox.put('heureArrivee', _formatTimeOfDay(heureArrivee!));
      settingsBox.put('heureDepart', _formatTimeOfDay(heureDepart!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Heures enregistrées avec succès !')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Définir les heures'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Heure d\'arrivée'),
              subtitle: Text(heureArrivee != null ? _formatTimeOfDay(heureArrivee!) : 'Non définie'),
              trailing: IconButton(
                icon: const Icon(Icons.access_time),
                onPressed: _selectHeureArrivee,
              ),
            ),
            ListTile(
              title: const Text('Heure de départ'),
              subtitle: Text(heureDepart != null ? _formatTimeOfDay(heureDepart!) : 'Non définie'),
              trailing: IconButton(
                icon: const Icon(Icons.access_time),
                onPressed: _selectHeureDepart,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _enregistrerHeures,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
