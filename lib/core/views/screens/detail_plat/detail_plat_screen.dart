
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class DetailPlatScreen extends StatefulWidget {
  final VoidCallback onBack;
  final int mealId;

  const DetailPlatScreen({
    super.key,
    required this.onBack,
    required this.mealId,
  });

  @override
  State<DetailPlatScreen> createState() => _DetailPlatScreenState();
}

class _DetailPlatScreenState extends State<DetailPlatScreen> {
  bool isFavorite = false;
  bool isLoading = true;
  bool isAddingToCart = false;
  bool hasError = false;

  int quantity = 1;

  Map<String, dynamic> meal = {};

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await ApiService.getMeal(widget.mealId);

      Map<String, dynamic> data = Map<String, dynamic>.from(response);

      // Récupération des données imbriquées.
      for (int i = 0; i < 3; i++) {
        if (data['data'] is Map) {
          data = Map<String, dynamic>.from(data['data']);
        } else if (data['meal'] is Map) {
          data = Map<String, dynamic>.from(data['meal']);
        } else {
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        meal = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement du plat : $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  String get mealName =>
      meal['name']?.toString() ?? 'Plat';

  String get mealCategory =>
      meal['category']?.toString() ?? '';

  String get mealDescription =>
      meal['description']?.toString() ?? '';

  double get unitPrice {
    final value = meal['indicative_price'] ??
        meal['price'] ??
        0;

    if (value is num) return value.toDouble();

    // Nettoyage des prix du type "2 500 F".
    final cleaned = value
        .toString()
        .replaceAll(RegExp(r'[^0-9.,-]'), '')
        .replaceAll(',', '.');

    return double.tryParse(cleaned) ?? 0;
  }

  double get totalPrice => unitPrice * quantity;

  String _formatPrice(num price) {
    final formatted = price.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < formatted.length; i++) {
      buffer.write(formatted[i]);

      final remaining = formatted.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(' ');
      }
    }

    return '${buffer.toString()} F';
  }

  String get mealPrice => _formatPrice(unitPrice);

  String get totalFormattedPrice => _formatPrice(totalPrice);

  String get mealImage =>
      meal['image_url']?.toString() ?? '';

  String get mealIngredients {
    final ingredients = meal['ingredients'];

    if (ingredients == null) return 'Non renseignés';

    if (ingredients is List) {
      if (ingredients.isEmpty) return 'Non renseignés';

      return ingredients.map((item) {
        if (item is Map) {
          return item['name']?.toString() ??
              item['label']?.toString() ??
              item['ingredient']?.toString() ??
              '';
        }

        return item.toString();
      }).where((item) => item.isNotEmpty).join(', ');
    }

    return ingredients.toString();
  }

  bool get isAvailable {
    final value = meal['is_available'];

    if (value == false || value == 0) return false;

    if (value is String) {
      return !['false', '0', 'no', 'indisponible']
          .contains(value.toLowerCase());
    }

    return true;
  }

  Future<void> _addToCart() async {
    if (isAddingToCart || !isAvailable) return;

    if (unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix de ce plat est invalide.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isAddingToCart = true;
    });

    try {
      await ApiService.addCartItem(
        mealId: widget.mealId,
        quantity: quantity,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$quantity repas ajoutés au panier pour $totalFormattedPrice',
          ),
          backgroundColor: AppColors.authGreen,
        ),
      );
    } catch (e) {
      debugPrint('Erreur ajout au panier : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible d’ajouter le plat au panier : $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.authGreen,
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 45,
                color: AppColors.muted,
              ),
              const SizedBox(height: 12),
              const Text(
                'Impossible de charger les informations du plat.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.ink),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadMeal,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: widget.onBack,
                child: const Text('Retour aux menus'),
              ),
            ],
          ),
        ),
      );
    }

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
    final imageIsNetwork = mealImage.startsWith('http');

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
            child: imageIsNetwork
                ? Image.network(
                    mealImage,
                    width: 125,
                    height: 125,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                : mealImage.isNotEmpty
                    ? Image.asset(
                        mealImage,
                        width: 125,
                        height: 125,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildImagePlaceholder();
                        },
                      )
                    : _buildImagePlaceholder(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mealCategory.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mealName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  mealDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mealPrice,
                  style: const TextStyle(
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

  Widget _buildImagePlaceholder() {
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
          const Center(
            child: Text('🍗', style: TextStyle(fontSize: 65)),
          ),
          const SizedBox(height: 18),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Ingrédients : ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: mealIngredients),
              ],
            ),
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 35),
          Text(
            'Description :',
            style: AppTextStyles.section.copyWith(
              fontSize: 25,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            mealName,
            style: GoogleFonts.allura(
              fontSize: 27,
              color: const Color(0xFF174B35),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            mealDescription.isEmpty
                ? 'Aucune description disponible pour ce plat.'
                : mealDescription,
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
    return Row(
      children: [
        const Icon(
          Icons.info_outline,
          size: 18,
          color: AppColors.muted,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Prix unitaire : $mealPrice. '
            'Total pour $quantity repas : $totalFormattedPrice.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  // QUANTITÉ
  Widget _buildQuantity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quantité',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 20,
          ),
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
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: quantity > 1
                    ? () {
                        setState(() {
                          quantity--;
                        });
                      }
                    : null,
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
        onPressed:
            isAddingToCart || !isAvailable ? null : _addToCart,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.authGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: isAddingToCart
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                isAvailable
                    ? 'Ajouter au panier • $totalFormattedPrice'
                    : 'Plat indisponible',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
