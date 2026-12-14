import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';
import 'package:manne_royale/core/services/geocoding_service.dart';

class AdresseLivraisonScreen extends StatefulWidget {
  final VoidCallback onBack;
  final ValueChanged<AddressResult> onConfirm;

  const AdresseLivraisonScreen({
    super.key,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  State<AdresseLivraisonScreen> createState() => _AdresseLivraisonScreenState();
}

class _AdresseLivraisonScreenState extends State<AdresseLivraisonScreen> {
  bool showAddressDetails = false;
  AddressResult? selectedAddress;

  bool isSearching = false;

  List<AddressResult> addressSuggestions = [];

  final TextEditingController addressController = TextEditingController();

  final TextEditingController precisionController = TextEditingController(
    text: 'Réception, entrée principale',
  );

  final TextEditingController etageController = TextEditingController();

  @override
  void dispose() {
    precisionController.dispose();
    etageController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [Expanded(child: _buildMap())]);
  }

  // EN-TÊTE
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Transform.scale(
              scale: 0.76,
              child: AppBackButton(onPressed: widget.onBack),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Adresse de livraison',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Sélectionnez votre point sur la carte',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 8,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CARTE DE LIVRAISON

  Widget _buildMap() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFE8F0E8),
      child: Stack(
        children: [
          // CARTE INTERACTIVE : TOUJOURS VISIBLE
          Positioned.fill(
            child: TrackingMapWidget(
              onLocationChanged: (adresse) {
                if (!mounted) return;
                setState(() {
                  selectedAddress = adresse;
                });
              },
            ),
          ),

          // REPÈRE CENTRAL
          const Positioned(
            left: 0,
            right: 0,
            top: 100,
            child: IgnorePointer(
              child: Icon(
                Icons.location_on,
                size: 45,
                color: AppColors.authGreen,
              ),
            ),
          ),

          // PANNEAU INFÉRIEUR DÉPLAÇABLE
          DraggableScrollableSheet(
            initialChildSize: 0.43,
            minChildSize: 0.20,
            maxChildSize: 0.82,
            snap: true,
            snapSizes: const [0.20, 0.43, 0.82],
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFCFCFA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                  children: [
                    // POIGNÉE DE GLISSEMENT
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Où livrer le repas ?',
                      style: AppTextStyles.section.copyWith(
                        fontSize: 16,
                        color: AppColors.authGreen,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Glissez la fiche ou déplacez la carte.',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 9,
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // POINT DE REMISE
                    Text(
                      'POINT DE REMISE',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAF7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.authGreen,
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedAddress?.name ?? 'Lieu de livraison',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF172B18),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  selectedAddress?.address ??
                                      'Localisation à confirmer sur la carte',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // PRÉCISION DE REMISE
                    Text(
                      'Précision de remise',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 7),

                    TextField(
                      controller: precisionController,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Réception, entrée principale',
                        hintStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ÉTAGE / PORTE
                    Text(
                      'Étage / porte (facultatif)',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 7),

                    TextField(
                      controller: etageController,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: '—',
                        hintStyle: const TextStyle(fontSize: 11),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Jusqu’à 10 % de réduction selon le point',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 9,
                        color: AppColors.olive,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // CONFIRMER
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: selectedAddress == null
                            ? null
                            : () => widget.onConfirm(selectedAddress!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF063B2B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Text(
                          'Confirmer cette adresse',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
