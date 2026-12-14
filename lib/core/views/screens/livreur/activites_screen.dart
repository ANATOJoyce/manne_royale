import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class ActivitesScreen extends StatelessWidget {
  const ActivitesScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5EB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'LMR · LIVE',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16834F),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              const Text(
                'Chargement — Zone Centre',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF07543A),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Scannez les lots avant départ.',
                style: TextStyle(fontSize: 10, color: Color(0xFF777777)),
              ),

              const SizedBox(height: 10),

              // Carte des repas livrés
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F3E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '75 repas livrés',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF153D2D),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Sac isotherme A · lot #IC-18',
                      style: TextStyle(fontSize: 9, color: Color(0xFF777777)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 9),

              // Zone d'arrivée
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EFE7),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Vous êtes\narrivés',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      height: 1.25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF527B32),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 9),

              // Boutons d'action
              _actionButton(
                context,
                'Scanner le transfert',
                () => _showMessage(
                  context,
                  'Le scanner sera connecté prochainement.',
                ),
              ),

              const SizedBox(height: 8),

              _actionButton(
                context,
                'Valider le lot',
                () => _showMessage(
                  context,
                  'La validation du lot sera disponible prochainement.',
                ),
              ),

              const SizedBox(height: 8),

              _actionButton(
                context,
                'Démarrer',
                () => _showMessage(
                  context,
                  'Le démarrage de la tournée sera disponible prochainement.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context,
    String label,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: 108,
      height: 39,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF173D20),
          foregroundColor: Colors.white,
          elevation: 0,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
