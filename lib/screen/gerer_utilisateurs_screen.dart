import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../model/employe.dart';
import 'modifier_employe_screen.dart';
import 'profil_employe_screen.dart';

class GererUtilisateursScreen extends StatefulWidget {
  const GererUtilisateursScreen({super.key});

  @override
  State<GererUtilisateursScreen> createState() => _GererUtilisateursScreenState();
}

class _GererUtilisateursScreenState extends State<GererUtilisateursScreen> {
  late Box<Employe> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<Employe>('employes');
  }

  void activerOuDesactiver(int index) {
    final employe = box.getAt(index);
    if (employe != null) {
      employe.isActive = !employe.isActive;
      employe.save();
      setState(() {});
    }
  }

  void supprimerEmploye(int index) {
    box.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final employes = box.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gérer les utilisateurs"),
        backgroundColor: Colors.blue,
      ),
      body: employes.isEmpty
          ? const Center(child: Text("Aucun employé trouvé"))
          : ListView.builder(
        itemCount: employes.length,
        itemBuilder: (context, index) {
          final employe = employes[index];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: ListTile(
              title: Text("${employe.nom} ${employe.prenom}"),
              subtitle: Text("ID: ${employe.id} • Actif: ${employe.isActive ? "Oui" : "Non"}"),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'voir':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfilEmployeScreen(index: index),
                        ),
                      );
                      break;
                    case 'modifier':
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ModifierEmployeScreen(index: index, employe: employe),
                        ),
                      ).then((_) => setState(() {}));
                      break;
                    case 'activer':
                      activerOuDesactiver(index);
                      break;
                    case 'supprimer':
                      supprimerEmploye(index);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'voir', child: Text("Voir profil")),
                  const PopupMenuItem(value: 'modifier', child: Text("Modifier")),
                  PopupMenuItem(
                    value: 'activer',
                    child: Text(employe.isActive ? "Désactiver" : "Activer"),
                  ),
                  const PopupMenuItem(value: 'supprimer', child: Text("Supprimer")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
