# pointage_solutech

Application Flutter de **pointage des employés** par **QR code, code PIN et empreinte digitale**.

---

## Table des matières
- [Description](#description)
- [Prérequis](#prérequis)
- [Installation](#installation)
- [Exécution sur différentes plateformes](#exécution-sur-différentes-plateformes)
    - [1. Sur un émulateur Android](#1-sur-un-émulateur-android)
    - [2. Sur un appareil Android](#2-sur-un-appareil-android)
    - [3. Sur iOS](#3-sur-ios)
    - [4. Sur navigateur Web (Chrome / Edge)](#4-sur-navigateur-web-chrome--edge)
    - [5. Sur Windows (Desktop)](#5-sur-windows-desktop)
- [Structure du projet](#structure-du-projet)
- [Contribuer](#contribuer)
- [Ressources](#ressources)

---

## Description
`pointage_solutech` est une application Flutter destinée à la gestion du pointage des employés.  
Fonctionnalités principales :
- Pointage par **QR Code**
- Pointage par **code PIN**
- Pointage par **empreinte digitale**
- Gestion des retards et lettres d’explication
- Tableau de bord RH avec génération de feuilles de présence et statistiques

---

## Prérequis
Avant de lancer le projet, assurez-vous d’avoir installé :
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart](https://dart.dev/get-dart) (installé avec Flutter)
- [Android Studio](https://developer.android.com/studio) avec **Android Emulator** et **SDK Android**
- **Xcode** sur Mac pour iOS
- Navigateur moderne (Chrome ou Edge)
- Windows 10 ou supérieur pour exécuter la version Desktop
- [Git](https://git-scm.com/) pour cloner le projet

---

## Installation
1. Cloner le dépôt :

git clone https://github.com/<votre-utilisateur>/pointage_solutech.git
cd pointage_solutech

2. Installer les dépendances Flutter :

flutter pub get

3. Vérifier la configuration de Flutter :

flutter doctor

Assurez-vous que tous les checkmarks sont verts pour les plateformes souhaitées.

## Exécution sur différentes plateformes

1. Sur un émulateur Android

Ouvrir Android Studio → AVD Manager → lancer un émulateur.

Dans le terminal :

flutter run -d <device_id>


Le device_id peut être obtenu avec :

flutter devices

2. Sur un appareil Android

Activer le mode développeur sur l’appareil.

Connecter l’appareil en USB et autoriser le debugging USB.

Lancer :

flutter run


L’app s’exécutera sur l’appareil connecté.

3. Sur iOS (nécessite Mac et Xcode)

Ouvrir le projet Flutter dans Xcode :

open ios/Runner.xcworkspace


Sélectionner l’appareil ou simulateur iOS dans Xcode.

Lancer l’application avec Xcode ou via terminal :

flutter run


Pour une version Release à publier sur App Store :

flutter build ios --release

4. Sur navigateur Web (Chrome / Edge)

S’assurer que Chrome ou Edge est installé.

Exécuter :

flutter run -d chrome


ou

flutter run -d edge


L’application s’ouvrira directement dans le navigateur.

5. Sur Windows (Desktop)

Assurez-vous que Flutter Desktop pour Windows est activé.

Exécuter :

flutter run -d windows


L’application sera compilée en .exe et lancée sur Windows.

Pour créer un fichier .exe de release :

flutter build windows --release

## Structure du projet

lib/ → code principal de l’application
assets/images/ → icônes et images utilisées
android/ → configuration Android
ios/ → configuration iOS
windows/ → configuration Windows Desktop
pubspec.yaml → dépendances et configuration Flutter

## Contribuer

Forker le projet

Créer une branche pour vos modifications :

git checkout -b ma-branche


Commit et push vos modifications

Créer une Pull Request

## Ressources utiles

https://docs.flutter.dev/
https://docs.flutter.dev/cookbook


