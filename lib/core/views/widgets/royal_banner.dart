import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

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
    'assets/images/menu_mixte_royal.jpeg',
    'assets/images/menu_poisson_royal.jpeg',
    'assets/images/menu_riz_arachide.jpeg',
  ];

  // Ratio réel (largeur / hauteur) de chaque image.
  // Ajuste-les si une image n'est pas exactement carrée.
  final List<double> _imageRatios = [752 / 449, 1, 1, 1];

  @override
  void initState() {
    super.initState();

    if (_images.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
        if (!mounted || !_pageController.hasClients) return;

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

  // Image qui remplit entièrement son cadre (le cadre a le ratio de l'image)
  Widget _buildImage(String image) {
    return Image.asset(
      image,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.white,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            size: 40,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  // OUVRIR L'IMAGE EN GRAND
  void _ouvrirImage(String image, double ratio) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        final screenSize = MediaQuery.of(dialogContext).size;

        const barHeight = 40.0;
        final maxWidth = screenSize.width - 40;
        final maxHeight = screenSize.height * 0.85 - barHeight;

        // Plus grande taille possible en gardant le ratio de l'image
        final imageWidth =
            maxWidth < maxHeight * ratio ? maxWidth : maxHeight * ratio;
        final imageHeight = imageWidth / ratio;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: imageWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: imageWidth,
                      height: imageHeight,
                      child: _buildImage(image),
                    ),

                    // BARRE BLANCHE EN BAS
                    Container(
                      width: imageWidth,
                      height: barHeight,
                      color: Colors.white,
                      padding: const EdgeInsets.only(right: 12),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(dialogContext),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close, size: 14, color: Colors.black),
                              SizedBox(width: 4),
                              Text(
                                'Fermer',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = width / _imageRatios[_currentIndex];

            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              width: width,
              height: height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _images.length,
                  onPageChanged: (index) {
                    if (!mounted) return;
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () =>
                          _ouvrirImage(_images[index], _imageRatios[index]),
                      child: _buildImage(_images[index]),
                    );
                  },
                ),
              ),
            );
          },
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