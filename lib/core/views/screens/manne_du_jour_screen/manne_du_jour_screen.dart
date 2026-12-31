
import 'package:flutter/material.dart';

import 'package:manne_royale/core/data/menus_data.dart';
import 'package:manne_royale/core/models/plat_model.dart';
import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class ManneDuJourScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(int) onOpenDetail;
  final VoidCallback onOpenPanier;
  final String categorie;

  const ManneDuJourScreen({
    super.key,
    required this.onBack,
    required this.onOpenDetail,
    required this.onOpenPanier,
    required this.categorie,
  });

  @override
  State<ManneDuJourScreen> createState() => _ManneDuJourScreenState();
}

class _ManneDuJourScreenState extends State<ManneDuJourScreen> {
  String selectedCategory = 'Tous';

  final List<String> categories = [
    'Tous',
    'Pèlerin',
    'Prince',
    'Royal',
  ];

  List<PlatModel> menus = menusData;

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();

    selectedCategory = categories.contains(widget.categorie)
        ? widget.categorie
        : 'Tous';

    _loadMenus();
  }

  // CHARGEMENT DES MENUS DEPUIS L'API
  Future<void> _loadMenus() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await ApiService.getMeals(
        category: selectedCategory == 'Tous'
            ? null
            : selectedCategory,
      );

      final loadedMenus = data
          .map(
            (item) => PlatModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        menus = loadedMenus;
        isLoading = false;
        hasError = false;
      });
    } catch (e) {
      debugPrint('Erreur chargement menus : $e');

      if (!mounted) return;

      setState(() {
        menus = menusData;
        isLoading = false;
        hasError = true;
      });
    }
  }

  // FILTRAGE DES MENUS
  List<PlatModel> get filteredMenus {
    if (selectedCategory == 'Tous') {
      return menus;
    }

    return menus.where((plat) {
      return plat.categorie.trim().toLowerCase() ==
          selectedCategory.trim().toLowerCase();
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(),
                const SizedBox(height: 14),
                _buildCategories(),
                const SizedBox(height: 12),
                _buildTariffInfo(),
                const SizedBox(height: 16),
                _buildMenuList(),
              ],
            ),
          ),
        ),
        _buildCartSummary(),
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
              'LES MENUS DU JOUR',
              style: TextStyle(
                fontSize: 10,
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
                  color: AppColors.olive,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 22,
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
        Text(
          'Manne du jour ${widget.categorie}',
          style: AppTextStyles.heading,
        ),
        Text(
          'Choisissez votre plat pour aujourd’hui.',
          style: AppTextStyles.body.copyWith(
            fontSize: 10,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  // FILTRES
  Widget _buildCategories() {
    return Row(
      children: categories.map((category) {
        final isSelected = selectedCategory == category;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 5),
            child: InkWell(
              onTap: () {
                if (selectedCategory == category) return;

                setState(() {
                  selectedCategory = category;
                });

                _loadMenus();
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.authGreen
                      : AppColors.tint,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // INFORMATION TARIFAIRE
  Widget _buildTariffInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.access_time,
            color: AppColors.leaf,
            size: 19,
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tarifs évolutifs',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              Text(
                'Prix fixé lors de la confirmation',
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

  // LISTE DES MENUS
  Widget _buildMenuList() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.authGreen,
          ),
        ),
      );
    }

    return Column(
      children: [
        if (hasError)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.wifi_off,
                  size: 16,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Serveur indisponible. Menus locaux affichés.',
                    style: TextStyle(fontSize: 9),
                  ),
                ),
                IconButton(
                  onPressed: _loadMenus,
                  icon: const Icon(
                    Icons.refresh,
                    size: 17,
                  ),
                ),
              ],
            ),
          ),
        if (filteredMenus.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: Text(
                'Aucun repas disponible dans cette catégorie.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.muted,
                ),
              ),
            ),
          ),
        ...filteredMenus.map((plat) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: plat.id == null
                  ? null
                  : () => widget.onOpenDetail(plat.id!),
              borderRadius: BorderRadius.circular(15),
              child: _buildMenuCard(plat),
            ),
          );
        }),
      ],
    );
  }

  // CARTE D'UN PLAT
  Widget _buildMenuCard(PlatModel plat) {
    final isNetworkImage = plat.image.startsWith('http');

    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isNetworkImage)
                  Image.network(
                    plat.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                else if (plat.image.isNotEmpty)
                  Image.asset(
                    plat.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                else
                  _buildImagePlaceholder(),
                Positioned(
                  top: 10,
                  left: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE9B7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      plat.categorie.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 9,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    plat.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatPrice(plat.prixIndicatif),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.authGreen,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      plat.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 7,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.arrow_forward,
                      size: 17,
                      color: AppColors.leaf,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // IMAGE PAR DÉFAUT
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.tint,
      child: const Icon(
        Icons.restaurant,
        color: AppColors.olive,
        size: 35,
      ),
    );
  }

  // FORMAT DU PRIX
  String _formatPrice(String price) {
    if (price.toLowerCase().contains('f')) {
      return price;
    }

    return '$price F';
  }

  // RÉSUMÉ DU PANIER
  Widget _buildCartSummary() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.authGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3 plats dans le panier',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  '3 861 F',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: widget.onOpenPanier,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.authGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 11,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  'Voir',
                  style: TextStyle(fontSize: 10),
                ),
                SizedBox(width: 9),
                Icon(
                  Icons.arrow_forward,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
