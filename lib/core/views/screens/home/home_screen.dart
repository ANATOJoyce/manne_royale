import 'package:flutter/material.dart';

import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/offer_card.dart';

class HomeScreen extends StatelessWidget {
  final Function(String) onOpenManneDuJour;
  const HomeScreen({super.key, required this.onOpenManneDuJour});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcome(),
              const SizedBox(height: 12),
              _buildRoyalBanner(),
              const SizedBox(height: 8),
              _buildWallet(),
              const SizedBox(height: 8),
              _buildCountdown(),
              const SizedBox(height: 5),
              _buildDailyOffers(),
            ],
          ),
        ),
      ),
    );
  }

  // EN-TÊTE

  // BIENVENUE
  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour Jean,',
          style: AppTextStyles.section.copyWith(fontSize: 20, height: 1.3),
        ),
        Text(
          'Votre expérience, à votre rythme.',
          style: AppTextStyles.body.copyWith(
            fontSize: 10,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // BANNIÈRE ROYAL
  Widget _buildRoyalBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 752 / 449,
        child: Image.asset(
          'assets/images/plan_royal.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF003B28),
              alignment: Alignment.center,
              child: const Text(
                'Plan Royal',
                style: TextStyle(
                  color: AppColors.amber,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // PORTEFEUILLE
  Widget _buildWallet() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MON PORTEFEUILLE',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 8,
                    color: AppColors.muted,
                  ),
                ),
                const Text(
                  '35 000 F',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.olive,
              size: 21,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.olive,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 23),
          ),
        ],
      ),
    );
  }

  // ANNULATION ET COMPTE À REBOURS
  Widget _buildCountdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check, size: 12, color: AppColors.olive),
              Expanded(
                child: Text(
                  'Annulation gratuite jusqu’à 23H59',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 8,
                    color: AppColors.olive,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE9E8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.trending_up, size: 10, color: AppColors.red),
                    SizedBox(width: 3),
                    Text(
                      'Prix évolutif',
                      style: TextStyle(
                        fontSize: 7,
                        color: AppColors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.olive, size: 24),
              const SizedBox(width: 8),
              const Text(
                '19:59:59',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 17,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const Spacer(),
              Text(
                'Tarif normal · 12h00 – 15h00',
                style: AppTextStyles.body.copyWith(
                  fontSize: 7,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // MANNE DU JOUR

  Widget _buildDailyOffers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Manne du Jour',
          style: AppTextStyles.section.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 5),

        OfferCard(
          icon: Icons.soup_kitchen_outlined,
          color: AppColors.leaf,
          title: 'Pèlerin',
          description: 'Menu très rapide et bien préparé',
          price: '1 000 F',
          bonus: '+200 F',
          onTap: () => onOpenManneDuJour('Pèlerin'),
        ),

        const SizedBox(height: 5),

        OfferCard(
          icon: Icons.restaurant_outlined,
          color: AppColors.olive,
          title: 'Prince',
          description: 'Portion riche variée et bien soignée',
          price: '2 200 F',
          bonus: '+280 F',
          onTap: () => onOpenManneDuJour('Prince'),
        ),

        const SizedBox(height: 5),

        OfferCard(
          icon: Icons.shopping_bag_outlined,
          color: AppColors.ink,
          title: 'Royal',
          description: 'Cuisine du chef céleste, plat signature',
          price: '7 500 F',
          bonus: '+400 F',
          premium: true,
          onTap: () => onOpenManneDuJour('Royal'),
        ),
      ],
    );
  }

  // CARTE D'UNE OFFRE
}
