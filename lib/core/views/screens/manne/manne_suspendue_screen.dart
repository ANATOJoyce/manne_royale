import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';

class ManneSuspendueScreen extends StatelessWidget {
  const ManneSuspendueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.olive,
        elevation: 0,
        title: Text('Manne Suspendue', style: AppTextStyles.section),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.volunteer_activism,
                    size: 45,
                    color: AppColors.olive,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Un repas offert, un sourire partagé',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Les bonnes volontés offrent des repas aux personnes '
                    'qui en ont besoin.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Text('Comment ça fonctionne ?', style: AppTextStyles.section),
            const SizedBox(height: 12),

            _buildStep(
              Icons.favorite_outline,
              'Un geste de générosité',
              'Une personne offre un repas à une personne dans le besoin.',
            ),
            _buildStep(
              Icons.restaurant_outlined,
              'Un repas disponible',
              'Le repas offert apparaît dans la liste des repas disponibles.',
            ),
            _buildStep(
              Icons.touch_app_outlined,
              'Premier cliqué, premier servi',
              'La première personne qui réclame le repas le reçoit.',
            ),

            const SizedBox(height: 25),

            Text('Repas disponibles', style: AppTextStyles.section),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.restaurant,
                    size: 40,
                    color: AppColors.olive,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Aucun repas disponible pour le moment.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Revenez plus tard pour découvrir les repas offerts.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.olive, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
