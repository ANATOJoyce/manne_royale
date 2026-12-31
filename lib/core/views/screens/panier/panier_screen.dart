
import 'package:flutter/material.dart';

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';

class PanierScreen extends StatefulWidget {
  final VoidCallback onBack;

  // Transmet le sous-total et le nombre de repas à l'écran parent.
  final void Function(num total, int quantity) onChooseAddress;

  const PanierScreen({
    super.key,
    required this.onBack,
    required this.onChooseAddress,
  });

  @override
  State<PanierScreen> createState() => _PanierScreenState();
}

class _PanierScreenState extends State<PanierScreen> {
  List<Map<String, dynamic>> articles = [];

  bool isLoading = true;
  bool isClearing = false;

  String? errorMessage;
  final Set<int> updatingItems = {};

  int get totalQuantity {
    return articles.fold<int>(
      0,
      (total, item) => total + _quantity(item),
    );
  }

  num get totalPrice {
    return articles.fold<num>(
      0,
      (total, item) => total + (_unitPrice(item) * _quantity(item)),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await ApiService.getCart();
      final items = _extractCartItems(response);

      if (!mounted) return;

      setState(() {
        articles = items;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  List<Map<String, dynamic>> _extractCartItems(
    Map<String, dynamic> response,
  ) {
    dynamic current = response;

    for (int i = 0; i < 4; i++) {
      if (current is List) {
        return current
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      if (current is! Map) break;

      final map = Map<String, dynamic>.from(current);

      for (final key in ['items', 'cart_items']) {
        if (map[key] is List) {
          return (map[key] as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        }
      }

      if (map['cart'] is Map) {
        current = map['cart'];
      } else if (map['data'] != null) {
        current = map['data'];
      } else {
        break;
      }
    }

    return [];
  }

  Map<String, dynamic> _meal(Map<String, dynamic> item) {
    final value = item['meal'] ?? item['plat'];

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  int _itemId(Map<String, dynamic> item) {
    final value = item['id'] ?? item['cart_item_id'];

    if (value is int) return value;

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _quantity(Map<String, dynamic> item) {
    final value = item['quantity'];

    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 1;
  }

  num _unitPrice(Map<String, dynamic> item) {
    final meal = _meal(item);

    final value = meal['indicative_price'] ??
        meal['price'] ??
        item['unit_price'] ??
        item['indicative_price'] ??
        item['price'] ??
        0;

    if (value is num) return value;

    return num.tryParse(
          value.toString().replaceAll(' ', '').replaceAll(',', '.'),
        ) ??
        0;
  }

  String _title(Map<String, dynamic> item) {
    final meal = _meal(item);

    return (meal['name'] ??
            meal['title'] ??
            item['name'] ??
            'Plat')
        .toString();
  }

  String _imageUrl(Map<String, dynamic> item) {
    final meal = _meal(item);

    return (meal['image_url'] ?? meal['image'] ?? '').toString();
  }

  String _category(Map<String, dynamic> item) {
    final meal = _meal(item);

    return (meal['category'] ?? '').toString();
  }

  String formatPrice(num price) {
    final value = price.round().toString();

    return '${value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ' ',
    )} F';
  }

  // Transmet les valeurs actuelles du panier à AccueilScreen.
  void _chooseAddress() {
    if (articles.isEmpty || isLoading) return;

    widget.onChooseAddress(totalPrice, totalQuantity);
  }

  Future<void> _changeQuantity(
    Map<String, dynamic> item,
    int newQuantity,
  ) async {
    final id = _itemId(item);

    if (id <= 0 || newQuantity < 1 || updatingItems.contains(id)) {
      return;
    }

    setState(() {
      updatingItems.add(id);
    });

    try {
      await ApiService.updateCartItem(
        itemId: id,
        quantity: newQuantity,
      );

      await _loadCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de modifier la quantité : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingItems.remove(id);
        });
      }
    }
  }

  Future<void> _removeItem(Map<String, dynamic> item) async {
    final id = _itemId(item);

    if (id <= 0 || updatingItems.contains(id)) return;

    setState(() {
      updatingItems.add(id);
    });

    try {
      await ApiService.removeCartItem(id);
      await _loadCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Article supprimé du panier.'),
          backgroundColor: AppColors.authGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de supprimer cet article : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingItems.remove(id);
        });
      }
    }
  }

  Future<void> _clearCart() async {
    if (articles.isEmpty || isClearing) return;

    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vider le panier ?'),
        content: const Text(
          'Tous les articles seront supprimés de votre panier.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Vider',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmation != true || !mounted) return;

    setState(() {
      isClearing = true;
    });

    try {
      await ApiService.clearCart();
      await _loadCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre panier a été vidé.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de vider le panier : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isClearing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.authGreen,
                  ),
                )
              : errorMessage != null
                  ? _buildError()
                  : articles.isEmpty
                      ? _buildEmptyCart()
                      : RefreshIndicator(
                          color: AppColors.authGreen,
                          onRefresh: _loadCart,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              8,
                              16,
                              15,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTitle(),
                                const SizedBox(height: 18),
                                ...articles.map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 12,
                                    ),
                                    child: _buildProductCard(item),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildDeliveryAddress(),
                                const SizedBox(height: 18),
                                _buildSummary(),
                                const SizedBox(height: 18),
                                _buildAddressButton(),
                                const SizedBox(height: 12),
                                _buildClearButton(),
                              ],
                            ),
                          ),
                        ),
        ),
      ],
    );
  }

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
              if (totalQuantity > 0)
                Positioned(
                  right: -3,
                  top: -4,
                  child: Container(
                    width: 19,
                    height: 19,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      totalQuantity > 99 ? '99+' : '$totalQuantity',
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
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mon panier',
          style: AppTextStyles.heading.copyWith(fontSize: 24),
        ),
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

  Widget _buildProductCard(Map<String, dynamic> item) {
    final quantity = _quantity(item);
    final id = _itemId(item);
    final isUpdating = updatingItems.contains(id);
    final imageUrl = _imageUrl(item);
    final category = _category(item);
    final price = _unitPrice(item) * quantity;

    return Container(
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
            child: _buildProductImage(imageUrl),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _title(item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                if (category.isNotEmpty)
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 8,
                      color: AppColors.muted,
                    ),
                  ),
                Text(
                  '$quantity repas',
                  style: const TextStyle(
                    fontSize: 8,
                    color: AppColors.muted,
                  ),
                ),
                Text(
                  formatPrice(price),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isUpdating)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.authGreen,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _quantityButton(
                      icon: Icons.remove,
                      onPressed: quantity > 1
                          ? () => _changeQuantity(item, quantity - 1)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      onPressed: () =>
                          _changeQuantity(item, quantity + 1),
                    ),
                  ],
                ),
              const SizedBox(height: 5),
              InkWell(
                onTap: isUpdating ? null : () => _removeItem(item),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: 58,
        height: 66,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    }

    return Image.asset(
      'assets/images/menu_riz_boeuf.png',
      width: 58,
      height: 66,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 58,
      height: 66,
      color: AppColors.tint,
      child: const Icon(
        Icons.restaurant,
        color: AppColors.olive,
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 23,
        height: 23,
        decoration: BoxDecoration(
          color: onPressed == null
              ? AppColors.border
              : AppColors.tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 13,
          color: onPressed == null
              ? AppColors.muted
              : AppColors.authGreen,
        ),
      ),
    );
  }

  Widget _buildDeliveryAddress() {
    return InkWell(
      onTap: _chooseAddress,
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
                    style: TextStyle(
                      fontSize: 8,
                      color: AppColors.muted,
                    ),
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
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.muted,
                ),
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
                style: TextStyle(
                  fontSize: 9,
                  color: AppColors.muted,
                ),
              ),
              Text(
                'À confirmer',
                style: TextStyle(
                  fontSize: 9,
                  color: AppColors.ink,
                ),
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

  Widget _buildAddressButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _chooseAddress,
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
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildClearButton() {
    return Center(
      child: TextButton.icon(
        onPressed: isClearing ? null : _clearCart,
        icon: const Icon(
          Icons.delete_outline,
          size: 16,
          color: Colors.redAccent,
        ),
        label: const Text(
          'Vider tout le panier',
          style: TextStyle(
            fontSize: 9,
            color: Colors.redAccent,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 40,
                color: AppColors.authGreen,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Votre panier est vide',
              style: AppTextStyles.heading.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez des plats pour les retrouver ici.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            TextButton(
              onPressed: widget.onBack,
              child: const Text(
                'Retour aux menus',
                style: TextStyle(
                  color: AppColors.authGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 45,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger votre panier.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _loadCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.authGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
