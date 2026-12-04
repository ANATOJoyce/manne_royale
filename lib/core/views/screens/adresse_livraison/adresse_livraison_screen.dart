import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/app_back_button.dart';
import 'package:manne_royale/core/views/widgets/map_background_painter.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';
import 'package:maplibre/maplibre.dart';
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
          Positioned.fill(
            child: TrackingMapWidget(
              onLocationChanged: (adresse) {
                if (!mounted) return;

                setState(() {
                  selectedAddress = adresse;
                  addressController.text = adresse.address;
                  addressSuggestions = [];
                });
              },
            ),
          ),

          // EN-TÊTE SUR LA CARTE
          Positioned(top: 26, left: 10, right: 10, child: _buildHeader()),

          // POSITION DE DÉPART
          const Positioned(
            left: 48,
            top: 90,
            child: CircleAvatar(
              radius: 6,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 4,
                backgroundColor: Color(0xFF4396D8),
              ),
            ),
          ),

          // REPÈRE DE LIVRAISON
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.of(context).size.height * 0.25,
            child: const IgnorePointer(
              child: Icon(
                Icons.location_on,
                size: 45,
                color: AppColors.authGreen,
              ),
            ),
          ),

          // PANNEAU INFÉRIEUR
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFFCFCFA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // INDICATEUR
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // TITRE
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
                        fontSize: 8,
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // POINT DE REMISE
                    Text(
                      'POINT DE REMISE',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),

                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        hintText: 'Rechercher un lieu, quartier, rue...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.authGreen,
                        ),
                        suffixIcon: isSearching
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),

                      onChanged: (value) async {
                        if (value.trim().length < 3) {
                          setState(() {
                            addressSuggestions = [];
                            isSearching = false;
                          });
                          return;
                        }

                        setState(() {
                          isSearching = true;
                        });

                        try {
                          final results = await GeocodingService.searchAddress(
                            value,
                          );

                          if (!mounted || addressController.text != value)
                            return;

                          setState(() {
                            addressSuggestions = results;
                            isSearching = false;
                          });

                          debugPrint(
                            'Suggestions trouvées : ${results.length}',
                          );
                        } catch (e) {
                          if (!mounted || addressController.text != value)
                            return;

                          setState(() {
                            addressSuggestions = [];
                            isSearching = false;
                          });

                          debugPrint('Erreur recherche adresse : $e');
                        }
                      },
                    ),

                    // SUGGESTIONS D'ADRESSES
                    if (addressSuggestions.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: addressSuggestions.map((address) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.location_on_outlined,
                                color: AppColors.authGreen,
                              ),
                              title: Text(
                                address.name,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                address.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 9,
                                  color: AppColors.muted,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  selectedAddress = address;
                                  addressController.text = address.address;
                                  addressSuggestions = [];
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),

                    const SizedBox(height: 14),
                    const SizedBox(height: 10),

                    // CARTE ADRESSE CLIQUABLE
                    InkWell(
                      onTap: () {
                        setState(() {
                          showAddressDetails = !showAddressDetails;
                        });
                      },
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAF7),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.authGreen,
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedAddress?.name ??
                                        'Aucun lieu sélectionné',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    selectedAddress?.address ?? 'Recherchez ou sélectionnez votre adresse',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 7,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              showAddressDetails
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.authGreen,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // DÉTAILS DE L'ADRESSE
                    if (showAddressDetails) ...[
                      const SizedBox(height: 18),

                      // PRÉCISION DE REMISE
                      Text(
                        'Précision de remise',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        controller: precisionController,
                        style: AppTextStyles.body.copyWith(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Réception, entrée principale',
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ÉTAGE / PORTE
                      Text(
                        'Étage / porte (facultatif)',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        controller: etageController,
                        style: AppTextStyles.body.copyWith(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: '—',
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // RÉDUCTION
                      Text(
                        'Jusqu’à 10 % de réduction selon le point',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 11,
                          color: AppColors.olive,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // CONFIRMATION
                      SizedBox(
                        width: double.infinity,
                        height: 48,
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
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
