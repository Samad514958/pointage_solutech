/*
 * pointage_solutech
 * Copyright © 2025 DJIMAH Samad
 * Tous droits réservés.
 */
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'model/employe.dart';
import 'model/pointage.dart';
import 'screen/accueil_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(EmployeAdapter());
  Hive.registerAdapter(PointageAdapter());


  await _openBoxSafely<Employe>('employes');
  await _openBoxSafely<Pointage>('pointages');
  await _openBoxSafely('settings');

  runApp(const MyApp());
}

/// Fonction pour ouvrir une box Hive de manière sécurisée.
/// Si l'ouverture échoue (ex: corruption), la box est supprimée puis recréée.
Future<void> _openBoxSafely<T>(String boxName) async {
  try {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<T>(boxName);
    }
  } catch (e) {
    debugPrint("Erreur lors de l'ouverture de la box '$boxName': $e");
    final dir = await getApplicationDocumentsDirectory();
    final boxPath = '${dir.path}/$boxName.hive';

    final boxFile = File(boxPath);
    if (await boxFile.exists()) {
      await boxFile.delete(); // supprime le fichier corrompu
      debugPrint("Box corrompue supprimée : $boxPath");
    }

    // Réouverture propre
    await Hive.openBox<T>(boxName);
    debugPrint("Box '$boxName' recréée proprement.");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pointage Solutech',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'),
      ],
      home: const AccueilScreen(),
    );
  }
}
