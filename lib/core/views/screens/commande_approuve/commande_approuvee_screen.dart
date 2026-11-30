import 'package:flutter/material.dart';

import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class CommandeApprouveeScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onTrackOrder;

  const CommandeApprouveeScreen({
    super.key,
    required this.onBack,
    required this.onTrackOrder,
  });

  static const Color darkGreen = Color(0xFF063B2B);
  static const Color successGreen = Color(0xFF086344);
  static const Color paleGreen = Color(0xFFE2F2E8);
  static const Color background = Color(0xFFFCFCF9);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                children: [
                  _buildSuccessMessage(),
                  const SizedBox(height: 18),
                  _buildPaymentConfirmation(),
                  const SizedBox(height: 18),
                  _buildOrderSummary(),
                  const SizedBox(height: 27),
                  _buildReference(),
                  const SizedBox(height: 8),
                  _buildTrackOrderButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EN-TÊTE
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          AppBackButton(onPressed: onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'COMMANDE',
              style: AppTextStyles.body.copyWith(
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: successGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              Positioned(
                right: -4,
                top: -5,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8B863),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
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

  // MESSAGE DE SUCCÈS
  Widget _buildSuccessMessage() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 88,
          height: 88,
          decoration: const BoxDecoration(
            color: paleGreen,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 69,
              height: 69,
              decoration: const BoxDecoration(
                color: successGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 48),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Commande approuvée',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading.copyWith(
            fontSize: 17,
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Commande confirmée après paiement.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            fontSize: 8,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // CONFIRMATION DU PAIEMENT
  Widget _buildPaymentConfirmation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCEBDD)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: successGreen, size: 16),
              const SizedBox(width: 7),
              Text(
                'Paiement confirmé',
                style: AppTextStyles.body.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 23),
              child: Text(
                'La cuisine peut préparer votre commande.',
                style: AppTextStyles.body.copyWith(
                  fontSize: 7,
                  color: AppColors.muted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFDCEBDD)),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Montant',
                style: AppTextStyles.body.copyWith(
                  fontSize: 8,
                  color: AppColors.muted,
                ),
              ),
              const Text(
                '3 861 F',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // RÉCAPITULATIF
  Widget _buildOrderSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Récapitulatif',
          style: AppTextStyles.heading.copyWith(fontSize: 13, color: darkGreen),
        ),
        const SizedBox(height: 9),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _buildOrderItem('Riz blanc au bœuf', '2', '2 574 F'),
              const SizedBox(height: 8),
              _buildOrderItem('Riz royal', '1', '1 287 F'),
              const SizedBox(height: 11),
              const Divider(height: 1, color: Color(0xFFE7EDE4)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Point de remise',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 8,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    'Hôtel Concorde',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItem(String name, String quantity, String price) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$name × $quantity',
            style: AppTextStyles.body.copyWith(
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: darkGreen,
            ),
          ),
        ),
        Text(
          price,
          style: AppTextStyles.body.copyWith(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
      ],
    );
  }

  // RÉFÉRENCE
  Widget _buildReference() {
    return Text(
      'Référence de commande disponible après validation',
      textAlign: TextAlign.center,
      style: AppTextStyles.body.copyWith(fontSize: 7, color: AppColors.muted),
    );
  }

  // BOUTON SUIVRE LA COMMANDE
  Widget _buildTrackOrderButton() {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: ElevatedButton(
        onPressed: onTrackOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Suivre ma commande',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
