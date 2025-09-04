import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../model/employe.dart';
import 'historique_pointage_screen.dart';

class HistoriqueEmployeListeScreen extends StatelessWidget {
  const HistoriqueEmployeListeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final employes = Hive.box<Employe>('employes').values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Historique des employés'),
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        itemCount: employes.length,
        itemBuilder: (context, index) {
          final employe = employes[index];
          return ListTile(
            leading: const Icon(Icons.history),
            title: Text('${employe.nom} ${employe.prenom}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoriquePointageScreen(employe: employe),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
