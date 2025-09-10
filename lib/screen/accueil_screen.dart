import 'package:flutter/material.dart';
import 'package:pointage_solutech/screen/qr_screen.dart';
import 'package:pointage_solutech/screen/empreinte_screen.dart';
import 'package:pointage_solutech/screen/pin_code_screen.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  void navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Système de Pointage'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            Center(
              child: Image.asset(
                'assets/images/logo_solutech.jpeg',
                height: 120,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "Méthodes de pointage",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildActionCard(
              context,
              title: "Entrer un code PIN",
              icon: Icons.lock,
              color: Colors.blue,
              onTap: () => navigateTo(context, const PinCodeScreen()),
            ),
            _buildActionCard(
              context,
              title: "Scanner un QR Code",
              icon: Icons.qr_code_scanner,
              color: Colors.green,
              onTap: () => navigateTo(context, const QrScreen()),
            ),
            _buildActionCard(
              context,
              title: "Empreinte digitale",
              icon: Icons.fingerprint,
              color: Colors.deepPurple,
              onTap: () => navigateTo(context, const EmpreinteScreen()),
            ),

            const Spacer(), // pousse le texte vers le bas

            // Texte de copyright
            const Text(
              "Copyright © 2025 DJIMAH Samad\n"
                  "Tous droits réservés.\n\n"
                  "Ce projet \"pointage_solutech\" est la propriété de DJIMAH Samad.\n"
                  "Vous pouvez utiliser, modifier ou distribuer ce projet uniquement avec l’autorisation explicite de l’auteur.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                height: 1.4,
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context,
      {required String title,
        required IconData icon,
        required Color color,
        required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: color.withOpacity(0.1),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
