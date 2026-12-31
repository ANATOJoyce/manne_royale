
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/manne_urgente_widget.dart';
import 'package:manne_royale/core/views/widgets/royal_banner.dart';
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
  Duration _remaining =
      const Duration(hours: 19, minutes: 59, seconds: 59);

  Timer? _countdownTimer;
  late Future<Map<String, dynamic>> _homeFuture;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHome();
    _startCountdown();
  }

  Future<Map<String, dynamic>> _loadHome() async {
    final response = await ApiService.getHome();

    // Accepte une réponse directement exploitable ou enveloppée dans data.
    if (response['data'] is Map) {
      return Map<String, dynamic>.from(response['data'] as Map);
    }

    return response;
  }

  void _refreshHome() {
    setState(() {
      _homeFuture = _loadHome();
    });
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted || _remaining.inSeconds <= 0) {
          timer.cancel();
          return;
        }

        setState(() {
          _remaining -= const Duration(seconds: 1);
        });
      },
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes =
        (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds =
        (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  String _money(dynamic value) {
    if (value == null) return '—';

    if (value is num) {
      return '${value.toStringAsFixed(0)} F';
    }

    final text = value.toString().trim();
    return text.isEmpty ? '—' : '$text F';
  }

  String _imageForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'pèlerin':
      case 'pelerin':
        return 'assets/images/menu_spaghetti.jpeg';
      case 'prince':
        return 'assets/images/menu_riz_arachide.jpeg';
      case 'royal':
        return 'assets/images/menu_poisson_royal.jpeg';
      default:
        return 'assets/images/menu_spaghetti.jpeg';
    }
  }

  Color _colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'pèlerin':
      case 'pelerin':
        return AppColors.leaf;
      case 'prince':
        return AppColors.olive;
      case 'royal':
        return AppColors.ink;
      default:
        return AppColors.olive;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.olive,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 40,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Impossible de charger votre accueil.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _refreshHome,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = snapshot.data ?? {};
            final user = data['user'] is Map
                ? Map<String, dynamic>.from(data['user'] as Map)
                : <String, dynamic>{};

            final firstName =
                user['first_name']?.toString().trim() ?? '';
            final walletBalance = data['wallet_balance'];
            final offers = data['offers'] is List
                ? List<dynamic>.from(data['offers'] as List)
                : <dynamic>[];

            return RefreshIndicator(
              color: AppColors.olive,
              onRefresh: () async {
                _refreshHome();
                try {
                  await _homeFuture;
                } catch (_) {
                  // L'erreur est affichée par le FutureBuilder.
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcome(firstName),
                    const SizedBox(height: 5),
                    const RoyalBanner(),
                    const SizedBox(height: 8),
                    _buildWallet(walletBalance),
                    const SizedBox(height: 8),
                    _buildCountdown(),
                    const SizedBox(height: 5),
                    _buildDailyOffers(offers),
                    const SizedBox(height: 15),
                    const DailyPollCard(),
                    const SizedBox(height: 30),
                    const ManneUrgenteWidget(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome(String firstName) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? 'Bonjour,' : 'Bonjour $firstName,',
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

  Widget _buildWallet(dynamic balance) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 12,
      ),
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
                Text(
                  _money(balance),
                  style: const TextStyle(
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
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 23,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdown() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check,
                size: 12,
                color: AppColors.olive,
              ),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE9E8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 10,
                      color: AppColors.red,
                    ),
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
              const Icon(
                Icons.access_time,
                color: AppColors.olive,
                size: 24,
              ),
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

  Widget _buildDailyOffers(List<dynamic> offers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Manne du Jour',
          style: AppTextStyles.section.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        if (offers.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Aucune offre disponible pour le moment.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          )
        else
          ...offers.map((item) {
            if (item is! Map) {
              return const SizedBox.shrink();
            }

            final offer = Map<String, dynamic>.from(item);
            final category =
                offer['category']?.toString() ?? '';
            final title = category.isNotEmpty
                ? category
                : offer['name']?.toString() ?? 'Manne';

            final description =
                offer['description']?.toString() ?? '';
            final price = _money(offer['indicative_price']);
            final bonusValue = offer['bonus'];
            final bonus = bonusValue == null
                ? ''
                : '+${_money(bonusValue)}';

            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: OfferCard(
                image: _imageForCategory(title),
                color: _colorForCategory(title),
                title: title,
                description: description,
                price: price,
                bonus: bonus,
                premium: title.toLowerCase() == 'royal',
                onTap: () => widget.onOpenManneDuJour(title),
              ),
            );
          }),
      ],
    );
  }
}
