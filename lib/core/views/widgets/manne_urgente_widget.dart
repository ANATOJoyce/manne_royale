import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';

class ManneUrgenteWidget extends StatelessWidget {
  final int pelerinQuantity;
  final int princeQuantity;
  final int royalQuantity;

  const ManneUrgenteWidget({
    super.key,
    this.pelerinQuantity = 3,
    this.princeQuantity = 4,
    this.royalQuantity = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TITRE
        Row(
          children: [
            const Icon(
              Icons.local_fire_department,
              color: AppColors.red,
              size: 19,
            ),
            const SizedBox(width: 5),
            Text(
              'URGENCE',
              style: AppTextStyles.section.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Manne Urgente',
              style: AppTextStyles.body.copyWith(
                fontSize: 11,
                color: AppColors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        // CATÉGORIES
        Row(
          children: [
            _urgentCategory('Pèlerin', pelerinQuantity),
            const SizedBox(width: 7),
            _urgentCategory('Prince', princeQuantity),
            const SizedBox(width: 7),
            _urgentCategory('Royal', royalQuantity),
          ],
        ),

        const SizedBox(height: 7),

        // INFORMATIONS
        Text(
          'Repas restants disponibles de 10h00 à 10h30.',
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  Widget _urgentCategory(String title, int quantity) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: AppTextStyles.body.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              quantity.toString(),
              style: AppTextStyles.section.copyWith(
                fontSize: 21,
                color: AppColors.olive,
              ),
            ),
            Text(
              'disponibles',
              style: AppTextStyles.body.copyWith(
                fontSize: 8,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
