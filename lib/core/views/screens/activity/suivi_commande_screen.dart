import 'package:flutter/material.dart';

class SuiviCommandeScreen extends StatelessWidget {
  final String numeroCommande;
  final int etapeActive; // fournie par AccueilScreen
  const SuiviCommandeScreen({
    super.key,
    this.etapeActive = 0,
    this.numeroCommande = 'MRP/9800-23-98651232',
  });

  static const List<String> etapes = [
    'En préparation',
    'En précuisson',
    'En cuisson',
    "En cours d'emballage",
    'En route',
  ];

  static const Color _vert = Color(0xFF299B70);
  static const Color _gris = Color(0xFFD9DCD6);
  static const Color _fond = Color(0xFFF8F9F5);
  static const Color _texte = Color(0xFF173D30);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fond,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 34),
              const Text(
                'Votre déjeuner se prépare',
                style: TextStyle(
                  color: _texte,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Commande $numeroCommande',
                style: const TextStyle(color: Color(0xFF858B85), fontSize: 10),
              ),
              const SizedBox(height: 75),
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(etapes.length, (index) {
                    final estAtteinte = index <= etapeActive;
                    final estActive = index == etapeActive;
                    final estTerminee = index < etapeActive;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 28,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: estAtteinte ? _vert : _gris,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 400),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: estAtteinte
                                      ? _texte
                                      : const Color(0xFFB5B9B3),
                                  fontWeight: estActive
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                                child: Text(etapes[index]),
                              ),
                            ],
                          ),
                        ),
                        if (index != etapes.length - 1)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            margin: const EdgeInsets.only(left: 3.5),
                            width: 1,
                            height: 16,
                            color: estTerminee ? _vert : _gris,
                          ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
