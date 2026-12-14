import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

// Colle ici toute la classe RoyalBanner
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
        if (!_pageController.hasClients || !mounted) return;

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

  // POPUP IMAGE AU CLIC

  // POPUP IMAGE AU CLIC
  void _ouvrirImage(String image) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (dialogContext) {
        final screenHeight = MediaQuery.of(dialogContext).size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // IMAGE
                SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.62,
                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),

                // PETITE BARRE DU BAS
                Container(
                  width: double.infinity,
                  height: 30,
                  color: const Color.fromARGB(255, 255, 255, 255),
                  padding: const EdgeInsets.only(right: 10),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.close, size: 12, color: Colors.black),
                          SizedBox(width: 2),
                          Text(
                            'Fermer',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
            ),
          ),
        ),

        // INDICATEURS DU CARROUSEL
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
