import 'package:flutter/material.dart';

import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class PanierScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onChooseAddress;

  const PanierScreen({
    super.key,
    required this.onBack,
    required this.onChooseAddress,
  });

  @override
  State<PanierScreen> createState() => _PanierScreenState();
}

class _PanierScreenState extends State<PanierScreen> {
  int rizBoeufQuantity = 2;
  int rizRoyalQuantity = 1;

  int get totalQuantity => rizBoeufQuantity + rizRoyalQuantity;

  int get totalPrice => (rizBoeufQuantity * 1287) + (rizRoyalQuantity * 1287);

  String formatPrice(int price) {
    return '${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ' ')} F';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(),

                const SizedBox(height: 18),

                _buildProductCard(
                  title: 'Riz blanc au bœuf',
                  quantity: rizBoeufQuantity,
                  image: 'assets/images/menu_riz_boeuf.png',
                  onDecrease: () {
                    if (rizBoeufQuantity > 1) {
                      setState(() => rizBoeufQuantity--);
                    }
                  },
                  onIncrease: () {
                    setState(() => rizBoeufQuantity++);
                  },
                ),

                const SizedBox(height: 12),

                _buildProductCard(
                  title: 'Riz royal',
                  quantity: rizRoyalQuantity,
                  image: 'assets/images/menu_riz_boeuf.png',
                  onDecrease: () {
                    if (rizRoyalQuantity > 1) {
                      setState(() => rizRoyalQuantity--);
                    }
                  },
                  onIncrease: () {
                    setState(() => rizRoyalQuantity++);
                  },
                ),

                const SizedBox(height: 20),

                _buildDeliveryAddress(),

                const SizedBox(height: 18),

                _buildSummary(),

                const SizedBox(height: 18),

                _buildAddressButton(),
              ],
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
          AppBackButton(onPressed: widget.onBack),

          const SizedBox(width: 10),

          const Expanded(
            child: Text(
              'VOTRE SÉLECTION',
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

  // TITRE
  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mon panier', style: AppTextStyles.heading.copyWith(fontSize: 24)),
        Text(
          '$totalQuantity plats prêts à être commandés.',
          style: AppTextStyles.body.copyWith(
            fontSize: 9,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // CARTE PRODUIT
  Widget _buildProductCard({
    required String title,
    required int quantity,
    required String image,
    required VoidCallback onDecrease,
    required VoidCallback onIncrease,
  }) {
    return Container(
      height: 82,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: 58,
              height: 66,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 58,
                  height: 66,
                  color: AppColors.tint,
                  child: const Icon(Icons.restaurant, color: AppColors.olive),
                );
              },
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),

                Text(
                  '$quantity repas',
                  style: const TextStyle(fontSize: 8, color: AppColors.muted),
                ),

                Text(
                  formatPrice(quantity * 1287),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ],
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _quantityButton(icon: Icons.remove, onPressed: onDecrease),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              _quantityButton(icon: Icons.add, onPressed: onIncrease),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 23,
        height: 23,
        decoration: BoxDecoration(
          color: AppColors.tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, size: 13, color: AppColors.authGreen),
      ),
    );
  }

  // ADRESSE DE LIVRAISON
  Widget _buildDeliveryAddress() {
    return InkWell(
      onTap: widget.onChooseAddress,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.tint,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: AppColors.olive,
              size: 20,
            ),

            const SizedBox(width: 9),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adresse de livraison',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'À préciser à l’étape suivante',
                    style: TextStyle(fontSize: 8, color: AppColors.muted),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward,
              color: AppColors.authGreen,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }

  // RÉCAPITULATIF
  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Récapitulatif',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.authGreen,
            ),
          ),

          const SizedBox(height: 9),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sous-total ($totalQuantity plats)',
                style: TextStyle(fontSize: 9, color: AppColors.muted),
              ),
              Text(
                formatPrice(totalPrice),
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.authGreen,
                ),
              ),
            ],
          ),

          const Divider(height: 14),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Livraison',
                style: TextStyle(fontSize: 9, color: AppColors.muted),
              ),
              Text(
                'À confirmer',
                style: TextStyle(fontSize: 9, color: AppColors.ink),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total provisoire',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.authGreen,
                ),
              ),
              Text(
                formatPrice(totalPrice),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.authGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BOUTON ADRESSE
  Widget _buildAddressButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: widget.onChooseAddress,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF063B2B),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: const Text(
          'Choisir une adresse de livraison',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
