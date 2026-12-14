import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/offer_card.dart';

class HomeScreen extends StatelessWidget {
  final Function(String) onOpenManneDuJour;
  final VoidCallback onOpenPortefeuille;

  const HomeScreen({
    super.key,
    required this.onOpenManneDuJour,
    required this.onOpenPortefeuille,
  });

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
              const RoyalBanner(),
              const SizedBox(height: 8),
              _buildWallet(),
              const SizedBox(height: 8),
              _buildCountdown(),
              const SizedBox(height: 5),
              _buildDailyOffers(),
              const SizedBox(height: 15),
              const DailyPollCard(),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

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
          GestureDetector(
            onTap: onOpenPortefeuille,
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
          image: 'assets/images/menu_spaghetti.jpeg',
          color: AppColors.leaf,
          title: 'Pèlerin',
          description: 'Menu très rapide et bien préparé',
          price: '1 000 F',
          bonus: '+200 F',
          onTap: () => onOpenManneDuJour('Pèlerin'),
        ),
        const SizedBox(height: 5),
        OfferCard(
          image: 'assets/images/menu_riz_arachide.jpeg',
          color: AppColors.olive,
          title: 'Prince',
          description: 'Portion riche variée et bien soignée',
          price: '2 200 F',
          bonus: '+280 F',
          onTap: () => onOpenManneDuJour('Prince'),
        ),
        const SizedBox(height: 5),
        OfferCard(
          image: 'assets/images/menu_poisson_royal.jpeg',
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
}

// ======================================================
// BANNER ROYAL : CARROUSEL ET AGRANDISSEMENT
// ======================================================

class RoyalBanner extends StatefulWidget {
  const RoyalBanner({super.key});

  @override
  State<RoyalBanner> createState() => _RoyalBannerState();
}

class _RoyalBannerState extends State<RoyalBanner> {
  final PageController _pageController = PageController();

  Timer? _timer;

  int _currentIndex = 0;

  final List<String> _images = [
    'assets/images/plan_royal.png',
    'assets/images/menu_royal.png',
    'assets/images/menu_poisson_royal.jpeg',
    'assets/images/menu_riz_arachide.jpeg',
  ];

  @override
  void initState() {
    super.initState();

    if (_images.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
        if (!_pageController.hasClients) return;

        final nextIndex = (_currentIndex + 1) % _images.length;

        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // OUVRIR L'IMAGE EN PLEIN ÉCRAN

  void _ouvrirImage(String image) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 12,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    image,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: MediaQuery.of(dialogContext).size.height * 0.45,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003B28),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Fermer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 752 / 449,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _ouvrirImage(_images[index]),
                  child: Image.asset(
                    _images[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    // Ne rien afficher si l'image est introuvable.
                    // Cela évite l'apparition du texte « Plan Royal ».
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
            ),
          ),
        ),

        if (_images.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_images.length, (index) {
              final selected = _currentIndex == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: selected ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: selected ? AppColors.olive : AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

// ======================================================
// SONDAGE DU JOUR
// ======================================================

class DailyPollCard extends StatefulWidget {
  const DailyPollCard({super.key});

  @override
  State<DailyPollCard> createState() => _DailyPollCardState();
}

class _DailyPollCardState extends State<DailyPollCard> {
  int? optionSelectionnee;
  bool afficherVotes = false;

  final List<String> options = [
    'Pinon + Viande de Boeuf',
    'Riz blanc + sauce arachide',
  ];

  final List<int> votes = [0, 0];

  void voter(int index) {
    setState(() {
      if (optionSelectionnee == index) {
        return;
      }

      if (optionSelectionnee != null) {
        votes[optionSelectionnee!]--;
      }

      optionSelectionnee = index;
      votes[index]++;

      afficherVotes = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalVotes = votes.reduce((a, b) => a + b);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDDF8D9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFC6EBC0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUE VOULEZ-VOUS MANGER  DEMAIN MIDI ?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B18),
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(Icons.check_circle, size: 13, color: AppColors.olive),
                    SizedBox(width: 5),
                    Text(
                      'Sélectionnez une option',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.access_time, size: 13, color: AppColors.olive),
                    SizedBox(width: 5),
                    Text(
                      'Se termine dans 2 h',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                ...List.generate(options.length, (index) {
                  final selectionne = optionSelectionnee == index;

                  final pourcentage = totalVotes == 0
                      ? 0.0
                      : votes[index] / totalVotes;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => voter(index),
                          child: Row(
                            children: [
                              Icon(
                                selectionne
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: AppColors.olive,
                                size: 23,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  options[index],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF172B18),
                                  ),
                                ),
                              ),
                              Text(
                                '${votes[index]}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 7),
                        Padding(
                          padding: const EdgeInsets.only(left: 33),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: afficherVotes ? pourcentage : 0,
                              minHeight: 9,
                              backgroundColor: const Color(0xFFC4E5BC),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.olive,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '08:42  ✓',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFC6EBC0)),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: TextButton(
              onPressed: () {
                setState(() {
                  afficherVotes = !afficherVotes;
                });
              },
              child: Text(
                afficherVotes ? 'Masquer les votes' : 'Voir les votes',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
