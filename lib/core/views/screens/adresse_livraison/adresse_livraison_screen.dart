
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geo;

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';

class AdresseLivraisonScreen extends StatefulWidget {
  final VoidCallback onBack;

  // L'adresse et son identifiant sont transmis au parent.
  final void Function(AddressResult adresse, int addressId) onConfirm;

  const AdresseLivraisonScreen({
    super.key,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  State<AdresseLivraisonScreen> createState() =>
      _AdresseLivraisonScreenState();
}

class _AdresseLivraisonScreenState
    extends State<AdresseLivraisonScreen> {
  AddressResult? selectedAddress;
  AddressResult? cameraTarget;

  bool afficherPointsLiaison = false;
  bool afficherPopupLiaison = true;
  bool isSearching = false;
  bool isGettingLocation = false;
  bool isSavingAddress = false;
  bool isLoadingAddresses = false;
  bool isLoadingLiaisonPoints = false;

  int? selectedLiaisonPointId;

  // ID de l'adresse enregistrée actuellement sélectionnée.
  int? selectedSavedAddressId;

  List<AddressResult> addressSuggestions = [];
  List<Map<String, dynamic>> savedAddresses = [];
  List<Map<String, dynamic>> liaisonPoints = [];

  Timer? searchDebounce;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  final TextEditingController addressController =
      TextEditingController();

  final TextEditingController precisionController =
      TextEditingController(
    text: 'Entrée principale, réception',
  );

  final TextEditingController etageController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedAddresses();
    _loadLiaisonPoints();
  }

  @override
  void dispose() {
    searchDebounce?.cancel();
    _sheetController.dispose();
    addressController.dispose();
    precisionController.dispose();
    etageController.dispose();
    super.dispose();
  }

  // CONVERSION DES DONNÉES API

  String _stringValue(dynamic value, [String fallback = '']) {
    return value?.toString() ?? fallback;
  }

  double? _doubleValue(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  int? _intValue(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  Map<String, dynamic>? _mapValue(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
  }

  // RÉCUPÉRER L'ID D'UNE ADRESSE DANS UNE RÉPONSE API

  int? _extractAddressId(dynamic response) {
    final map = _mapValue(response);
    if (map == null) return null;

    // Les clés les plus courantes sont vérifiées en priorité.
    for (final key in ['address_id', 'id']) {
      final id = _intValue(map[key]);
      if (id != null && id > 0) return id;
    }

    // Certaines API encapsulent l'adresse dans data ou address.
    for (final key in [
      'data',
      'address',
      'result',
      'created_address',
    ]) {
      final nested = map[key];

      if (nested is Map || nested is Map<String, dynamic>) {
        final id = _extractAddressId(nested);
        if (id != null) return id;
      }
    }

    return null;
  }

  // RECHERCHER UNE ADRESSE CRÉÉE DANS LA LISTE RECHARGÉE

  int? _findSavedAddressId(AddressResult adresse) {
    for (final item in savedAddresses) {
      final label = _stringValue(
        item['label'] ?? item['name'],
      );

      final address = _stringValue(item['address']);

      final latitude = _doubleValue(item['latitude']);
      final longitude = _doubleValue(item['longitude']);

      final sameLabel =
          label.trim().toLowerCase() ==
          adresse.name.trim().toLowerCase();

      final sameAddress =
          address.trim().toLowerCase() ==
          adresse.address.trim().toLowerCase();

      final sameCoordinates =
          latitude != null &&
          longitude != null &&
          (latitude - adresse.latitude).abs() < 0.0001 &&
          (longitude - adresse.longitude).abs() < 0.0001;

      if ((sameLabel && sameAddress) ||
          (sameAddress && sameCoordinates) ||
          (sameLabel && sameCoordinates)) {
        final id = _intValue(item['id'] ?? item['address_id']);

        if (id != null && id > 0) return id;
      }
    }

    return null;
  }

  // CHARGER LES ADRESSES ENREGISTRÉES

  Future<void> _loadSavedAddresses() async {
    if (!mounted) return;

    setState(() {
      isLoadingAddresses = true;
    });

    try {
      final response = await ApiService.getAddresses();

      if (!mounted) return;

      setState(() {
        savedAddresses = response
            .map((item) => _mapValue(item))
            .whereType<Map<String, dynamic>>()
            .toList();
        isLoadingAddresses = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingAddresses = false;
      });

      debugPrint('Erreur chargement adresses : $e');
    }
  }

  // CHARGER LES POINTS DE LIAISON

  Future<void> _loadLiaisonPoints() async {
    if (!mounted) return;

    setState(() {
      isLoadingLiaisonPoints = true;
    });

    try {
      final response = await ApiService.getLiaisonPoints();

      if (!mounted) return;

      setState(() {
        liaisonPoints = response
            .map((item) => _mapValue(item))
            .whereType<Map<String, dynamic>>()
            .toList();

        isLoadingLiaisonPoints = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingLiaisonPoints = false;
      });

      debugPrint('Erreur chargement points de liaison : $e');
    }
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
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.ink,
                      ),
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
    // Une nouvelle recherche signifie que l'adresse enregistrée
    // précédemment sélectionnée n'est plus celle qui est choisie.
    if (selectedSavedAddressId != null) {
      setState(() {
        selectedSavedAddressId = null;
      });
    }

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
      final results =
          await GeocodingService.searchAddress(query);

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
          content: Text(
            'Impossible de rechercher cette adresse.',
          ),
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
      selectedLiaisonPointId = null;
      selectedSavedAddressId = null;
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
      selectedSavedAddressId = null;
    });

    try {
      final serviceEnabled =
          await geo.Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Active la localisation de ton téléphone.',
        );
      }

      var permission =
          await geo.Geolocator.checkPermission();

      if (permission == geo.LocationPermission.denied) {
        permission =
            await geo.Geolocator.requestPermission();
      }

      if (permission == geo.LocationPermission.denied ||
          permission == geo.LocationPermission.deniedForever) {
        throw Exception(
          'Autorisation de localisation refusée.',
        );
      }

      final position =
          await geo.Geolocator.getCurrentPosition(
        locationSettings: const geo.LocationSettings(
          accuracy: geo.LocationAccuracy.high,
        ),
      );

      final adresse =
          await GeocodingService.reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;

      setState(() {
        selectedAddress = adresse;
        cameraTarget = adresse;
        selectedLiaisonPointId = null;
        selectedSavedAddressId = null;
        addressController.text = 'Ma position';
        isGettingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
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

    if (afficherPointsLiaison && liaisonPoints.isEmpty) {
      _loadLiaisonPoints();
    }
  }

  // SÉLECTIONNER UN POINT DE LIAISON API

  void selectionnerPointLiaison(
    Map<String, dynamic> point,
  ) {
    FocusScope.of(context).unfocus();

    final name = _stringValue(
      point['name'] ?? point['label'],
      'Point de liaison',
    );

    final address = _stringValue(
      point['address'] ?? point['description'],
    );

    final latitude = _doubleValue(
      point['latitude'] ?? point['lat'],
    );

    final longitude = _doubleValue(
      point['longitude'] ?? point['lng'] ?? point['lon'],
    );

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Les coordonnées de ce point de liaison sont indisponibles.',
          ),
        ),
      );
      return;
    }

    final adresse = AddressResult(
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    setState(() {
      selectedAddress = adresse;
      cameraTarget = adresse;
      selectedLiaisonPointId = _intValue(point['id']);
      selectedSavedAddressId = null;
      addressController.text = adresse.name;
      addressSuggestions = [];
      afficherPointsLiaison = false;
    });
  }

  // ADRESSE MODIFIÉE PAR LE DÉPLACEMENT DE LA CARTE

  void onMapAddressChanged(AddressResult adresse) {
    if (!mounted) return;

    setState(() {
      selectedAddress = adresse;
      selectedLiaisonPointId = null;
      selectedSavedAddressId = null;
      addressController.text = adresse.name;
      addressSuggestions = [];
    });
  }

  // SÉLECTIONNER UNE ADRESSE DÉJÀ ENREGISTRÉE

  void _selectSavedAddress(
    Map<String, dynamic> item,
  ) {
    final addressId = _intValue(
      item['id'] ?? item['address_id'],
    );

    if (addressId == null || addressId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Identifiant de cette adresse indisponible. '
            'Veuillez actualiser vos adresses.',
          ),
        ),
      );
      return;
    }

    final name = _stringValue(
      item['label'] ?? item['name'],
      'Adresse enregistrée',
    );

    final address = _stringValue(item['address']);

    final latitude = _doubleValue(item['latitude']);
    final longitude = _doubleValue(item['longitude']);

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cette adresse ne possède pas de coordonnées GPS.',
          ),
        ),
      );
      return;
    }

    final adresse = AddressResult(
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    FocusScope.of(context).unfocus();

    setState(() {
      selectedAddress = adresse;
      cameraTarget = adresse;
      selectedLiaisonPointId =
          _intValue(item['liaison_point_id']);
      selectedSavedAddressId = addressId;
      addressController.text = name;
      addressSuggestions = [];
    });
  }

  // ENREGISTRER OU RÉUTILISER L'ADRESSE

  Future<void> _confirmAddress() async {
    if (selectedAddress == null || isSavingAddress) {
      return;
    }

    final adresse = selectedAddress!;

    if (adresse.name.trim().isEmpty ||
        adresse.address.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner une adresse complète.',
          ),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSavingAddress = true;
    });

    try {
      int? addressId;

      // CAS 1 : une adresse enregistrée a été sélectionnée.
      // On réutilise son ID sans créer de doublon.
      if (selectedSavedAddressId != null) {
        addressId = selectedSavedAddressId;
      } else {
        // CAS 2 : nouvelle adresse.
        final response = await ApiService.addAddress(
          label: adresse.name.trim(),
          address: adresse.address.trim(),
          latitude: adresse.latitude,
          longitude: adresse.longitude,
          precision: precisionController.text.trim().isEmpty
              ? null
              : precisionController.text.trim(),
          floorDoor: etageController.text.trim().isEmpty
              ? null
              : etageController.text.trim(),
          liaisonPointId: selectedLiaisonPointId,
        );

        // On tente d'abord de récupérer l'ID dans la réponse POST.
        addressId = _extractAddressId(response);

        // Si l'API ne renvoie pas directement l'ID,
        // on recharge les adresses enregistrées.
        if (addressId == null) {
          await _loadSavedAddresses();

          if (!mounted) return;

          addressId = _findSavedAddressId(adresse);
        }
      }

      if (!mounted) return;

      // Ne jamais continuer avec un identifiant absent.
      if (addressId == null || addressId <= 0) {
        throw Exception(
          'L’adresse a été enregistrée, mais son identifiant '
          'n’a pas pu être récupéré. Veuillez actualiser vos adresses.',
        );
      }

      // Actualisation de la liste sans réenregistrer l'adresse.
      await _loadSavedAddresses();

      if (!mounted) return;

      setState(() {
        isSavingAddress = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selectedSavedAddressId != null
                ? 'Adresse sélectionnée avec succès.'
                : 'Adresse enregistrée avec succès.',
          ),
          backgroundColor: AppColors.authGreen,
        ),
      );

      // Transmission de l'adresse ET de son identifiant.
      widget.onConfirm(adresse, addressId);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSavingAddress = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: _buildMap(),
    );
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
            snapAnimationDuration:
                const Duration(milliseconds: 250),
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFCFCFA),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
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
                        padding: const EdgeInsets.fromLTRB(
                          14,
                          0,
                          14,
                          22,
                        ),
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
                                          selectedAddress?.address ??
                                              'Choisissez votre point de remise',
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

                            // ADRESSES ENREGISTRÉES

                            if (isLoadingAddresses) ...[
                              const LinearProgressIndicator(
                                color: AppColors.authGreen,
                              ),
                              const SizedBox(height: 8),
                            ],

                            if (savedAddresses.isNotEmpty) ...[
                              _buildSavedAddresses(),
                              const SizedBox(height: 14),
                            ],

                            // RECHERCHE D'ADRESSE

                            _label('ADRESSE'),

                            const SizedBox(height: 7),

                            TextField(
                              controller: addressController,
                              onChanged: onSearchChanged,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                hintText:
                                    'Saisir une adresse ou un lieu',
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
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : IconButton(
                                        onPressed: isGettingLocation
                                            ? null
                                            : utiliserMaPosition,
                                        icon: const Icon(
                                          Icons.my_location,
                                          color: AppColors.authGreen,
                                          size: 19,
                                        ),
                                      ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding:
                                    const EdgeInsets.symmetric(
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
                                  border: Border.all(
                                    color: AppColors.border,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children:
                                      addressSuggestions.map((adresse) {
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
                                        style: const TextStyle(
                                          fontSize: 9,
                                        ),
                                      ),
                                      onTap: () =>
                                          selectionnerAdresse(adresse),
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

                            _textField(
                              controller: etageController,
                              hint: '—',
                            ),

                            const SizedBox(height: 14),

                            // CONFIRMER

                            SizedBox(
                              height: 45,
                              child: ElevatedButton(
                                onPressed: selectedAddress == null ||
                                        isSavingAddress
                                    ? null
                                    : _confirmAddress,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF145738),
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      AppColors.border,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: isSavingAddress
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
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
                                icon: const Icon(
                                  Icons.near_me,
                                  size: 17,
                                ),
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

  // ADRESSES ENREGISTRÉES

  Widget _buildSavedAddresses() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MES ADRESSES ENREGISTRÉES',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.authGreen,
            ),
          ),
          const SizedBox(height: 6),
          ...savedAddresses.map((item) {
            final name = _stringValue(
              item['label'] ?? item['name'],
              'Adresse enregistrée',
            );

            final address = _stringValue(item['address']);

            final latitude = _doubleValue(item['latitude']);
            final longitude = _doubleValue(item['longitude']);

            final itemId = _intValue(
              item['id'] ?? item['address_id'],
            );

            final isSelected =
                selectedSavedAddressId != null &&
                selectedSavedAddressId == itemId;

            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.location_on_outlined,
                color: AppColors.authGreen,
                size: 20,
              ),
              title: Text(
                name,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                size: 18,
              ),
              onTap: latitude == null ||
                      longitude == null ||
                      itemId == null
                  ? null
                  : () => _selectSavedAddress(item),
            );
          }),
        ],
      ),
    );
  }

  // LISTE DES POINTS DE LIAISON API

  Widget _buildPointsLiaison() {
    final Map<String, List<Map<String, dynamic>>> groupedPoints = {};

    for (final point in liaisonPoints) {
      final zone = _stringValue(
        point['zone'] ?? point['zone_name'],
        'Autres points',
      );

      groupedPoints.putIfAbsent(zone, () => []);
      groupedPoints[zone]!.add(point);
    }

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

          if (isLoadingLiaisonPoints)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.authGreen,
                ),
              ),
            )
          else if (liaisonPoints.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Aucun point de liaison disponible pour le moment.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.muted,
                ),
              ),
            )
          else
            ...groupedPoints.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    entry.key.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.muted,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const Divider(height: 12),
                  ...entry.value.map((point) {
                    final name = _stringValue(
                      point['name'] ?? point['label'],
                      'Point de liaison',
                    );

                    final address = _stringValue(
                      point['address'] ?? point['description'],
                    );

                    final latitude = _doubleValue(
                      point['latitude'] ?? point['lat'],
                    );

                    final longitude = _doubleValue(
                      point['longitude'] ??
                          point['lng'] ??
                          point['lon'],
                    );

                    final pointId = _intValue(point['id']);

                    final estSelectionne =
                        selectedLiaisonPointId != null &&
                        selectedLiaisonPointId == pointId;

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
                        name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        address,
                        style: const TextStyle(fontSize: 10),
                      ),
                      trailing: estSelectionne
                          ? const Icon(
                              Icons.check,
                              color: AppColors.authGreen,
                              size: 18,
                            )
                          : const Icon(
                              Icons.chevron_right,
                              size: 18,
                            ),
                      onTap: latitude == null || longitude == null
                          ? null
                          : () => selectionnerPointLiaison(point),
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
    );
  }
}

// EN-TÊTE FIXE DU PANNEAU

class _SheetHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  final VoidCallback onTapHandle;

  const _SheetHeaderDelegate({
    required this.onTapHandle,
  });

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
  bool shouldRebuild(
    covariant _SheetHeaderDelegate oldDelegate,
  ) {
    return false;
  }
}
