import 'package:flutter/material.dart';

import 'package:manne_royale/core/utils/app_colors.dart';

class CommandeScreen extends StatelessWidget {
  const CommandeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),

        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildErrorIllustration(),

                  const SizedBox(height: 14),

                  const Text('😉', style: TextStyle(fontSize: 30)),

                  const SizedBox(height: 34),

                  const Text(
                    'Oooops! Pas de Manne aujourd’hui',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Vous avez été sanctionné pour\n'
                    'votre grand retard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Commander prochainement\n'
                    'entre 12:01 PM et 7:59 AM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // EN-TÊTE
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'COMMANDE',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppColors.muted,
              ),
            ),
          ),

          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.authGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),

              Positioned(
                right: -3,
                top: -4,
                child: Container(
                  width: 17,
                  height: 17,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ILLUSTRATION
  Widget _buildErrorIllustration() {
    return Container(
      width: 98,
      height: 98,
      decoration: const BoxDecoration(
        color: Color(0xFFD93636),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'X',
        style: TextStyle(
          color: Colors.white,
          fontSize: 85,
          fontWeight: FontWeight.w500,
          height: 1,
        ),
      ),
    );
  }
}
