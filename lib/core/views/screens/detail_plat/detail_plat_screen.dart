import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class DetailPlatScreen extends StatefulWidget {
  final VoidCallback onBack;

  const DetailPlatScreen({super.key, required this.onBack});

  @override
  State<DetailPlatScreen> createState() => _DetailPlatScreenState();
}

class _DetailPlatScreenState extends State<DetailPlatScreen> {
  bool isFavorite = false;

  int quantity = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppBackButton(onPressed: widget.onBack),

                const SizedBox(height: 18),

                _buildDishHeader(),

                const SizedBox(height: 22),

                _buildIngredientsAndDescription(),

                const SizedBox(height: 24),

                _buildPriceInfo(),

                const SizedBox(height: 22),

                _buildQuantity(),

                const SizedBox(height: 22),

                _buildAddToCartButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // PRÉSENTATION DU PLAT
  Widget _buildDishHeader() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/menu_riz_boeuf.jpeg',
              width: 125,
              height: 125,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 125,
                  height: 125,
                  color: AppColors.tint,
                  child: const Icon(
                    Icons.restaurant,
                    size: 45,
                    color: AppColors.olive,
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PÈLERIN DU JOUR',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Riz blanc au bœuf',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),

                const SizedBox(height: 3),

                const Text(
                  'Bœuf, riz et légumes',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),

                const SizedBox(height: 10),

                const Text(
                  '1 287 F',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {
              setState(() {
                isFavorite = !isFavorite;
              });
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : AppColors.olive,
            ),
          ),
        ],
      ),
    );
  }

  // INGRÉDIENTS ET DESCRIPTION
  Widget _buildIngredientsAndDescription() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 25, 22, 25),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F4E9),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Text('🍗', style: TextStyle(fontSize: 65))),

          const SizedBox(height: 18),

          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Ingredients: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text:
                      'Riz, haricot vert, bœuf frit, oignons, tomates, birgule',
                ),
              ],
            ),
            style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink),
          ),

          const SizedBox(height: 35),

          Text(
            'Description:',
            style: AppTextStyles.section.copyWith(
              fontSize: 25,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Description:',
            style: GoogleFonts.allura(
              fontSize: 27,
              color: const Color(0xFF174B35),
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            'Riz blanc au bœuf échancré et fécondé à la mamelle d’une vache douce. Saveur d’amende à la fraise vanillée du fromage Parisien. Préparée avec l’eau douce de Kpime',
            style: GoogleFonts.allura(
              fontSize: 24,
              height: 1.4,
              color: const Color(0xFF174B35),
            ),
          ),
        ],
      ),
    );
  }

  // INFORMATION SUR LE PRIX
  Widget _buildPriceInfo() {
    return const Tooltip(
      message: 'Le prix actuel sera figé à la confirmation de la commande.',
      child: Icon(Icons.info_outline, size: 18, color: AppColors.muted),
    );
  }

  // QUANTITÉ
  Widget _buildQuantity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quantité',
          style: TextStyle(fontSize: 14, color: AppColors.muted),
        ),

        const SizedBox(height: 10),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$quantity repas',
                  style: const TextStyle(fontSize: 17, color: AppColors.ink),
                ),
              ),

              IconButton(
                onPressed: () {
                  if (quantity > 1) {
                    setState(() {
                      quantity--;
                    });
                  }
                },
                icon: const Icon(Icons.remove_circle_outline),
              ),

              IconButton(
                onPressed: () {
                  setState(() {
                    quantity++;
                  });
                },
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // AJOUTER AU PANIER
  Widget _buildAddToCartButton() {
    return SizedBox(
      width: double.infinity,
      height: 68,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$quantity repas ajoutés au panier')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.authGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: const Text(
          'Ajouter au panier',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
