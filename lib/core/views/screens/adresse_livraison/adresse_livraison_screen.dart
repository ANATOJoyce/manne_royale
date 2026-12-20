import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:manne_royale/core/data/points_liaison_data.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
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
  AddressResult? selectedAddress;
  AddressResult? cameraTarget;

  bool afficherPointsLiaison = false;
  bool afficherPopupLiaison = true;
  bool isSearching = false;
  bool isGettingLocation = false;

  List<AddressResult> addressSuggestions = [];

  Timer? searchDebounce;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  final TextEditingController addressController = TextEditingController();

  final TextEditingController precisionController = TextEditingController(
    text: 'Entrée principale, réception',
  );

  final TextEditingController etageController = TextEditingController();

  @override
  void dispose() {
    searchDebounce?.cancel();
    _sheetController.dispose();
    addressController.dispose();
    precisionController.dispose();
    etageController.dispose();
    super.dispose();
  }

  // AGRANDIR / RÉDUIRE LE PANNEAU

  void _basculerPanneau() {
    if (!_sheetController.isAttached) return;

    final taille = _sheetController.size;
    final cible = taille >= 0.85 ? 0.42 : 0.92;

    _sheetController.animateTo(
      cible,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  // POP-UP D'INFORMATION

  void afficherInformationLiaison() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.amber,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_rounded,
                      color: AppColors.ink,
                      size: 21,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'POINT DE LIAISON',
                        style: AppTextStyles.section.copyWith(
                          fontSize: 19,
                          height: 1.2,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      icon: const Icon(Icons.close, color: AppColors.ink),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  'Les points de liaison sont des lieux communs '
                  'de retrait de Manne, situés à 500 mètres au plus '
                  'aux alentours de votre zone de commande.',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14,
                    height: 1.3,
                    color: AppColors.ink,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  'Attention à ne pas être en retard',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 10,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // POP-UP PRINCIPAL POINT DE LIAISON

  Widget _buildPopupLiaison() {
    if (!afficherPopupLiaison) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 12,
      left: 18,
      right: 18,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(13, 10, 10, 10),
          decoration: BoxDecoration(
            color: AppColors.amber,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    color: AppColors.ink,
                    size: 19,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'POINT DE LIAISON',
                      style: AppTextStyles.section.copyWith(
                        fontSize: 17,
                        color: AppColors.ink,
                        height: 1.2,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        afficherPopupLiaison = false;
                      });
                    },
                    child: const Icon(
                      Icons.close,
                      color: AppColors.ink,
                      size: 21,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Choisissez des points de liaison et gagnez '
                'jusqu’à 20 % de réduction sur vos commandes',
                style: AppTextStyles.body.copyWith(
                  fontSize: 16,
                  height: 1.3,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: afficherInformationLiaison,
                  child: Container(
                    width: 23,
                    height: 23,
                    decoration: const BoxDecoration(
                      color: AppColors.canvas,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline,
                      color: AppColors.ink,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // RECHERCHE D'ADRESSE

  void onSearchChanged(String value) {
    searchDebounce?.cancel();

    if (value.trim().length < 3) {
      setState(() {
        addressSuggestions = [];
        isSearching = false;
      });
      return;
    }

    searchDebounce = Timer(
      const Duration(milliseconds: 600),
      () => rechercherAdresses(value),
    );
  }

  Future<void> rechercherAdresses(String query) async {
    if (!mounted) return;

    setState(() {
      isSearching = true;
    });

    try {
      final results = await GeocodingService.searchAddress(query);

      if (!mounted) return;

      setState(() {
        addressSuggestions = results;
        isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        addressSuggestions = [];
        isSearching = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de rechercher cette adresse.'),
        ),
      );
    }
  }

  void selectionnerAdresse(AddressResult adresse) {
    searchDebounce?.cancel();
    FocusScope.of(context).unfocus();

    setState(() {
      selectedAddress = adresse;
      cameraTarget = adresse;
      addressController.text = adresse.name;
      addressSuggestions = [];
      afficherPointsLiaison = false;
    });
  }

  // POSITION GPS DU CLIENT

  Future<void> utiliserMaPosition() async {
    FocusScope.of(context).unfocus();

    setState(() {
      isGettingLocation = true;
      addressSuggestions = [];
    });

    try {
      final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Active la localisation de ton téléphone.');
      }

      var permission = await geo.Geolocator.checkPermission();

      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
      }

      if (permission == geo.LocationPermission.denied ||
          permission == geo.LocationPermission.deniedForever) {
        throw Exception('Autorisation de localisation refusée.');
      }

      final position = await geo.Geolocator.getCurrentPosition(
        locationSettings: const geo.LocationSettings(
          accuracy: geo.LocationAccuracy.high,
        ),
      );

      final adresse = await GeocodingService.reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;

      setState(() {
        selectedAddress = adresse;
        cameraTarget = adresse;
        addressController.text = 'Ma position';
        isGettingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  // AFFICHER LES POINTS DE LIAISON

  void seRendreAuPoint() {
    FocusScope.of(context).unfocus();

    setState(() {
      afficherPointsLiaison = !afficherPointsLiaison;
      addressSuggestions = [];
    });
  }

  // SÉLECTIONNER UN POINT DE LIAISON

  void selectionnerPointLiaison(AddressResult point) {
    FocusScope.of(context).unfocus();

    setState(() {
      selectedAddress = point;
      cameraTarget = point;
      addressController.text = point.name;
      addressSuggestions = [];
      afficherPointsLiaison = false;
    });
  }

  // ADRESSE MODIFIÉE PAR LE DÉPLACEMENT DE LA CARTE

  void onMapAddressChanged(AddressResult adresse) {
    if (!mounted) return;

    setState(() {
      selectedAddress = adresse;
      addressController.text = adresse.name;
      addressSuggestions = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(child: _buildMap());
  }

  Widget _buildMap() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFE8F0E8),
      child: Stack(
        children: [
          // CARTE

          Positioned.fill(
            child: TrackingMapWidget(
              cameraTarget: cameraTarget,
              onLocationChanged: onMapAddressChanged,
            ),
          ),

          // POP-UP POINT DE LIAISON
          _buildPopupLiaison(),

          // PANNEAU BLANC DÉPLAÇABLE
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.68,
            minChildSize: 0.22,
            maxChildSize: 0.92,
            snap: true,
            snapSizes: const [0.22, 0.68, 0.92],
            snapAnimationDuration: const Duration(milliseconds: 250),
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
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  child: CustomScrollView(
                    controller: scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      // EN-TÊTE FIXE

                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SheetHeaderDelegate(
                          onTapHandle: _basculerPanneau,
                        ),
                      ),

                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 8),

                            // POINT DE REMISE
                            _label('POINT DE REMISE'),

                            const SizedBox(height: 7),

                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF5E7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                                horizontal: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: AppColors.authGreen,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          selectedAddress?.name ??
                                              'Aucun point sélectionné',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.authGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          selectedAddress?.address ?? 'Choisissez votre point de remise',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.circle,
                                    color: AppColors.authGreen,
                                    size: 10,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // RECHERCHE D'ADRESSE
                            _label('ADRESSE'),

                            const SizedBox(height: 7),

                            TextField(
                              controller: addressController,
                              onChanged: onSearchChanged,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                hintText: 'Saisir une adresse ou un lieu',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  size: 19,
                                  color: AppColors.authGreen,
                                ),
                                suffixIcon: isSearching
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: SizedBox(
                                          width: 15,
                                          height: 15,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : IconButton(
                                        onPressed: utiliserMaPosition,
                                        icon: const Icon(
                                          Icons.my_location,
                                          color: AppColors.authGreen,
                                          size: 19,
                                        ),
                                      ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 13,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                              ),
                            ),

                            // SUGGESTIONS
                            if (addressSuggestions.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: addressSuggestions.map((adresse) {
                                    return ListTile(
                                      dense: true,
                                      leading: const Icon(
                                        Icons.location_on_outlined,
                                        color: AppColors.authGreen,
                                        size: 19,
                                      ),
                                      title: Text(
                                        adresse.name,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        adresse.address,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 9),
                                      ),
                                      onTap: () => selectionnerAdresse(adresse),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],

                            // POSITION GPS
                            if (isGettingLocation) ...[
                              const SizedBox(height: 8),
                              const LinearProgressIndicator(
                                color: AppColors.authGreen,
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Récupération de votre position...',
                                style: TextStyle(fontSize: 10),
                              ),
                            ],

                            const SizedBox(height: 14),

                            // PRÉCISION
                            _label('PRÉCISION'),

                            const SizedBox(height: 7),

                            _textField(
                              controller: precisionController,
                              hint: 'Entrée principale, réception',
                            ),

                            const SizedBox(height: 12),

                            // ÉTAGE / PORTE
                            _label('Étage / porte'),

                            const SizedBox(height: 7),

                            _textField(controller: etageController, hint: '—'),

                            const SizedBox(height: 14),

                            // CONFIRMER
                            SizedBox(
                              height: 45,
                              child: ElevatedButton(
                                onPressed: selectedAddress == null
                                    ? null
                                    : () => widget.onConfirm(selectedAddress!),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF145738),
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppColors.border,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Confirmer ce point',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            const Text(
                              'Bénéficiez d’une réduction jusqu’à 10 % '
                              'en vous rapprochant d’un point de livraison.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.muted,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // SE RENDRE AU POINT
                            SizedBox(
                              height: 45,
                              child: OutlinedButton.icon(
                                onPressed: seRendreAuPoint,
                                icon: const Icon(Icons.near_me, size: 17),
                                label: Text(
                                  afficherPointsLiaison
                                      ? 'Masquer les points de liaison'
                                      : 'Se rendre à ce point',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.authGreen,
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                              ),
                            ),

                            // POINTS DE LIAISON
                            if (afficherPointsLiaison) ...[
                              const SizedBox(height: 14),
                              _buildPointsLiaison(),
                            ],
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // LISTE DES POINTS DE LIAISON

  Widget _buildPointsLiaison() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'POINTS DE LIAISON DISPONIBLES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    afficherPointsLiaison = false;
                  });
                },
                icon: const Icon(Icons.close, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ...pointsLiaisonParZone.map((zone) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                Text(
                  zone.nom,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.muted,
                    letterSpacing: 0.7,
                  ),
                ),

                const Divider(height: 12),

                ...zone.points.map((point) {
                  final estSelectionne =
                      selectedAddress?.name == point.name &&
                      selectedAddress?.latitude == point.latitude &&
                      selectedAddress?.longitude == point.longitude;

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      estSelectionne
                          ? Icons.check_circle
                          : Icons.location_on_outlined,
                      color: AppColors.authGreen,
                      size: 20,
                    ),
                    title: Text(
                      point.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      point.address,
                      style: const TextStyle(fontSize: 10),
                    ),
                    trailing: estSelectionne
                        ? const Icon(
                            Icons.check,
                            color: AppColors.authGreen,
                            size: 18,
                          )
                        : const Icon(Icons.chevron_right, size: 18),
                    onTap: () => selectionnerPointLiaison(point),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  // LABELS

  Widget _label(String text) {
    return Text(
      text,
      style: AppTextStyles.body.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      ),
    );
  }

  // CHAMPS DE SAISIE

  Widget _textField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

// EN-TÊTE FIXE DU PANNEAU

class _SheetHeaderDelegate extends SliverPersistentHeaderDelegate {
  final VoidCallback onTapHandle;

  const _SheetHeaderDelegate({required this.onTapHandle});

  static const double _height = 84;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: const Color(0xFFFCFCFA),
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // POIGNÉE

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapHandle,
            child: SizedBox(
              height: 28,
              width: double.infinity,
              child: Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Où remettre le repas ?',
            style: AppTextStyles.section.copyWith(
              fontSize: 17,
              color: AppColors.authGreen,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            'Cette adresse sert aussi au clustering logistique.',
            style: AppTextStyles.body.copyWith(
              fontSize: 9,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SheetHeaderDelegate oldDelegate) {
    return false;
  }
}
