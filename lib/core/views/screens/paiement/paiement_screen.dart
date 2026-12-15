
import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class PaiementScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onPaymentSuccess;

  const PaiementScreen({
    super.key,
    required this.onBack,
    required this.onPaymentSuccess,
  });

  @override
  State<PaiementScreen> createState() => _PaiementScreenState();
}

class _PaiementScreenState extends State<PaiementScreen> {
  bool isPersonal = true;

  static const Color darkGreen = Color(0xFF063B2B);
  static const Color lightBackground = Color(0xFFF8FAF7);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: lightBackground,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 17),
                    _buildAccountSelector(),
                    const SizedBox(height: 11),
                    _buildWallet(),
                    const SizedBox(height: 13),
                    _buildOrderSummary(),
                    const SizedBox(height: 13),
                    _buildRecharge(),
                    const SizedBox(height: 13),
                    _buildPayButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EN-TÊTE
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          AppBackButton(onPressed: widget.onBack),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'FINALISER LA COMMANDE',
              style: AppTextStyles.body.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // TITRE
  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paiement',
          style: AppTextStyles.heading.copyWith(
            fontSize: 23,
            color: darkGreen,
          ),
        ),
        Text(
          'Paiement requis avant préparation.',
          style: AppTextStyles.body.copyWith(
            fontSize: 10,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // CHOIX DU PORTEFEUILLE
  Widget _buildAccountSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF2EA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildAccountOption('Personnel', true),
          _buildAccountOption('Business', false),
        ],
      ),
    );
  }

  Widget _buildAccountOption(String label, bool personal) {
    final selected = isPersonal == personal;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPersonal = personal;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 7,
                backgroundColor: selected
                    ? const Color(0xFFDDEEE2)
                    : Colors.transparent,
                child: Text(
                  personal ? 'P' : 'B',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF18734D),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? darkGreen : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PORTEFEUILLE
  Widget _buildWallet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF086044), Color(0xFF003B2C)],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPersonal ? 'MON PORTEFEUILLE' : 'PORTEFEUILLE BUSINESS',
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            '36 500 F',
            style: TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Solde disponible',
            style: TextStyle(fontSize: 9, color: Colors.white70),
          ),
          const SizedBox(height: 11),
          Container(height: 0.5, color: Colors.white30),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Après paiement',
                style: TextStyle(fontSize: 9, color: Colors.white70),
              ),
              Text(
                '32 639 F',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFE8C77D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // RÉCAPITULATIF DE LA COMMANDE
  Widget _buildOrderSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Votre commande',
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _summaryLine('3 repas', '3 861 F'),
              const Divider(height: 14, color: AppColors.border),
              _summaryLine('Point de remise', 'Hôtel Concorde'),
              const SizedBox(height: 6),
              _summaryLine('Frais éventuels', 'À confirmer'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            color: AppColors.muted,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
      ],
    );
  }

  // RECHARGEMENT
  Widget _buildRecharge() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recharger mon portefeuille',
          style: AppTextStyles.body.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 29,
                height: 29,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5F1E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF168052),
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'T-Money · Flooz',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Options de rechargement',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 8,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                color: Color(0xFF168052),
                size: 18,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // BOUTON PAYER
  Widget _buildPayButton() {
    return Column(
      children: [
        Center(
          child: Text(
            'Total final présenté avant débit',
            style: AppTextStyles.body.copyWith(
              fontSize: 8,
              color: AppColors.muted,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: widget.onPaymentSuccess,
            style: ElevatedButton.styleFrom(
              backgroundColor: darkGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Payer 3 861 F',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
