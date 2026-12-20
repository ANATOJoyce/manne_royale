import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/views/widgets/manne_urgente_widget.dart';

import 'package:manne_royale/core/views/widgets/royal_banner.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/offer_card.dart';
import 'package:manne_royale/core/views/widgets/daily_poll_card.dart';

class HomeScreen extends StatefulWidget {
  final Function(String) onOpenManneDuJour;
  final VoidCallback onOpenPortefeuille;

  const HomeScreen({
    super.key,
    required this.onOpenManneDuJour,
    required this.onOpenPortefeuille,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // COMPTE À REBOURS
  Duration _remaining = const Duration(hours: 19, minutes: 59, seconds: 59);

  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds <= 0) {
        timer.cancel();
        return;
      }

      setState(() {
        _remaining -= const Duration(seconds: 1);
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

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
              const SizedBox(height: 5),
              const RoyalBanner(),
              const SizedBox(height: 8),
              _buildWallet(),
              const SizedBox(height: 8),
              _buildCountdown(),
              const SizedBox(height: 5),
              _buildDailyOffers(),
              const SizedBox(height: 15),
              const DailyPollCard(),
              const SizedBox(height: 30),

              const ManneUrgenteWidget(),
              const SizedBox(height: 15),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  // BIENVENUE

  // BIENVENUE
  Widget _buildWelcome() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour Jean,',
                style: AppTextStyles.section.copyWith(
                  fontSize: 20,
                  height: 1.3,
                ),
              ),
              Text(
                'Votre expérience, à votre rythme.',
                style: AppTextStyles.body.copyWith(
                  fontSize: 10,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        Image.asset(
          'assets/images/logo.png',
          width: 60,
          height: 60,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  // PORTEFEUILLE
  Widget _buildWallet() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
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
                    fontSize: 10,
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
          GestureDetector(
            onTap: widget.onOpenPortefeuille,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.olive,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 23),
            ),
          ),
        ],
      ),
    );
  }

  // ANNULATION ET COMPTE À REBOURS
  Widget _buildCountdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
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
              Text(
                _formattedCountdown,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 17,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const Spacer(),
              Text(
                'Tarif normal · 12h00 – 15h00',
                style: AppTextStyles.body.copyWith(
                  fontSize: 8,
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
        const SizedBox(height: 10),
        OfferCard(
          image: 'assets/images/menu_spaghetti.jpeg',
          color: AppColors.leaf,
          title: 'Pèlerin',
          description: 'Menu très rapide et bien préparé',
          price: '1 000 F',
          bonus: '+200 F',
          onTap: () => widget.onOpenManneDuJour('Pèlerin'),
        ),
        const SizedBox(height: 5),
        OfferCard(
          image: 'assets/images/menu_riz_arachide.jpeg',
          color: AppColors.olive,
          title: 'Prince',
          description: 'Portion riche variée et bien soignée',
          price: '2 200 F',
          bonus: '+280 F',
          onTap: () => widget.onOpenManneDuJour('Prince'),
        ),
        const SizedBox(height: 5),
        OfferCard(
          image: 'assets/images/menu_poisson_royal.jpeg',
          color: AppColors.ink,
          title: 'Royal',
          description: 'Cuisine du chef Ciselée ,Plat signature',
          price: '7 500 F',
          bonus: '+400 F',
          premium: true,
          onTap: () => widget.onOpenManneDuJour('Royal'),
        ),
      ],
    );
  }
}
