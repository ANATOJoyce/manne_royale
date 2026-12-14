import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_journee_screen.dart';
import 'package:manne_royale/core/views/widgets/livreur_bottom_navigation.dart';
import 'package:manne_royale/core/views/screens/livreur/chargement_screen.dart';

class ScannerRepasScreen extends StatelessWidget {
  const ScannerRepasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statut en haut à droite
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'LMR · LIVE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: AppColors.olive,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Titre
                    const Text(
                      'Ma journée La Manne',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.olive,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Plage 11h30–13h00 · Zone Centre',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),

                    // Carte repas assignés
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.olive,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '142 repas assignés',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '22 stops · 2 ravitaillements prévus',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Carte tournée
                    Container(
                      width: double.infinity,
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _TourneeIndicator(),
                          SizedBox(height: 12),
                          Text(
                            'TOURNÉE CENTRE',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 0.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bouton
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChargementScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.olive,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Commencer le chargement',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Barre de navigation
            LivreurBottomNavigation(
              selectedIndex: 0,
              onTap: (index) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaJourneeScreen(initialIndex: index),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TourneeIndicator extends StatelessWidget {
  const _TourneeIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        children: [
          const _Dot(),
          Expanded(child: Container(height: 1.5, color: AppColors.olive)),
          const _Dot(ring: true),
          Expanded(child: Container(height: 1.5, color: AppColors.olive)),
          const _Dot(),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool ring;

  const _Dot({this.ring = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: ring ? AppColors.tint : AppColors.olive,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.olive, width: 2),
      ),
      child: ring
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.olive,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
