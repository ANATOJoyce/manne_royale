import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:maplibre/maplibre.dart';
import 'package:geolocator/geolocator.dart' as geo;

import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/services/routing_service.dart';
import 'package:manne_royale/core/services/livreur_location_service.dart';

class TrackingMapWidget extends StatefulWidget {
  final VoidCallback? onLivreurArrive;

  // Appelé à chaque seconde de la simulation client :
  // progression (0 à 1) et minutes restantes.
  final void Function(double progression, int minutesRestantes)? onProgress;

  final AddressResult? cameraTarget;
  final AddressResult? destination;
  final ValueChanged<AddressResult>? onLocationChanged;

  // Active le GPS réel pour le livreur.
  final bool modeLivreur;

  const TrackingMapWidget({
    super.key,
    this.destination,
    this.onLocationChanged,
    this.onLivreurArrive,
    this.onProgress,
    this.cameraTarget,
    this.modeLivreur = false,
  });

  @override
  State<TrackingMapWidget> createState() => _TrackingMapWidgetState();
}

class _TrackingMapWidgetState extends State<TrackingMapWidget> {
  RouteResult? route;
  String? routeError;
  bool isLoading = true;

  MapController? mapController;

  // Requêtes d'itinéraire.
  int requestId = 0;

  // Requêtes indépendantes de géocodage.
  int selectionRequestId = 0;
  Timer? selectionDebounce;

  // Simulation côté client.
  Timer? simulationTimer;
  double progression = 0;

  // GPS réel côté livreur.
  final LivreurLocationService locationService = LivreurLocationService();

  geo.Position? positionGps;
  Geographic? dernierePositionItineraire;
  bool arriveeSignalee = false;

  static const Geographic restaurant = Geographic(lon: 1.2150, lat: 6.1350);

  Geographic get client {
    return Geographic(
      lon: widget.destination?.longitude ?? 1.2300,
      lat: widget.destination?.latitude ?? 6.1280,
    );
  }

  bool get isSelectionMode => widget.onLocationChanged != null;
  bool get isDriverMode => widget.modeLivreur;

  Geographic? get positionLivreur {
    if (isDriverMode) {
      if (positionGps == null) return null;

      return Geographic(
        lon: positionGps!.longitude,
        lat: positionGps!.latitude,
      );
    }

    if (route == null || route!.coordinates.isEmpty) {
      return null;
    }

    final lastIndex = route!.coordinates.length - 1;
    final index = (progression * lastIndex).round().clamp(0, lastIndex);

    return Geographic(
      lon: route!.coordinates[index][0],
      lat: route!.coordinates[index][1],
    );
  }

  double get distanceRestante {
    if (route == null) return 0;

    if (isDriverMode && positionGps != null) {
      return geo.Geolocator.distanceBetween(
        positionGps!.latitude,
        positionGps!.longitude,
        client.lat,
        client.lon,
      );
    }

    return route!.distance * (1 - progression);
  }

  int get minutesRestantes {
    if (route == null) return 0;

    if (isDriverMode) {
      return (route!.duration / 60).ceil();
    }

    return ((route!.duration * (1 - progression)) / 60).ceil();
  }

  String get distanceLabel {
    final distance = distanceRestante;

    if (distance >= 1000) {
      return '${(distance / 1000).toStringAsFixed(1)} km';
    }

    return '${distance.round()} m';
  }

  @override
  void initState() {
    super.initState();

    if (isSelectionMode) {
      isLoading = false;
      return;
    }

    if (isDriverMode) {
      demarrerGPSLivreur();
    } else {
      chargerItineraireClient();
    }
  }

  @override
  void didUpdateWidget(covariant TrackingMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final destinationChanged =
        oldWidget.destination?.latitude != widget.destination?.latitude ||
        oldWidget.destination?.longitude != widget.destination?.longitude;

    if (destinationChanged && !isSelectionMode) {
      if (isDriverMode && positionGps != null) {
        unawaited(
          chargerItineraireLivreur(
            Geographic(lon: positionGps!.longitude, lat: positionGps!.latitude),
          ),
        );
      } else if (!isDriverMode) {
        unawaited(chargerItineraireClient());
      }
    }

    if (widget.cameraTarget != null &&
        (oldWidget.cameraTarget?.latitude != widget.cameraTarget?.latitude ||
            oldWidget.cameraTarget?.longitude !=
                widget.cameraTarget?.longitude)) {
      deplacerVers(widget.cameraTarget!);
    }
  }

  // ==================================================
  // DÉPLACEMENT DE LA CARTE VERS UNE ADRESSE
  // ==================================================

  Future<void> deplacerVers(AddressResult adresse) async {
    final controller = mapController;

    if (controller == null) return;

    try {
      await controller.animateCamera(
        CameraUpdate.position(
          center: Geographic(lon: adresse.longitude, lat: adresse.latitude),
          zoom: 16,
        ),
        animation: const CameraAnimation.ease(
          duration: Duration(milliseconds: 900),
        ),
      );
    } catch (e) {
      debugPrint('Erreur déplacement carte : $e');
    }
  }

  // ==================================================
  // SUIVI CLIENT
  // ==================================================

  Future<void> chargerItineraireClient() async {
    simulationTimer?.cancel();

    final currentRequest = ++requestId;

    setState(() {
      isLoading = true;
      routeError = null;
      route = null;
      progression = 0;
    });

    try {
      final resultat = await RoutingService.getRoute(
        startLongitude: restaurant.lon,
        startLatitude: restaurant.lat,
        endLongitude: client.lon,
        endLatitude: client.lat,
      );

      if (!mounted || currentRequest != requestId) return;

      setState(() {
        route = resultat;
        isLoading = false;
      });

      demarrerSimulation();

      // Première notification dès le départ du livreur.
      widget.onProgress?.call(0, minutesRestantes);
    } catch (e) {
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        routeError = 'Impossible de calculer le trajet.';
        isLoading = false;
      });
    }
  }

  void demarrerSimulation() {
    simulationTimer?.cancel();

    if (route == null || route!.coordinates.length < 2) {
      return;
    }

    simulationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        progression += 1 / 120;

        if (progression >= 1) {
          progression = 1;
          timer.cancel();
        }
      });

      widget.onProgress?.call(progression, minutesRestantes);

      if (progression >= 1) {
        widget.onLivreurArrive?.call();
      }
    });
  }

  // ==================================================
  // GPS REEL DU LIVREUR
  // ==================================================

  Future<void> demarrerGPSLivreur() async {
    if (widget.destination == null) {
      setState(() {
        isLoading = false;
        routeError = 'Aucune destination de livraison définie.';
      });
      return;
    }

    try {
      final position = await locationService.obtenirPositionActuelle();

      if (!mounted) return;

      setState(() {
        positionGps = position;
        routeError = null;
      });

      verifierArrivee(position);

      await chargerItineraireLivreur(
        Geographic(lon: position.longitude, lat: position.latitude),
      );

      if (!mounted) return;

      await locationService.demarrerSuivi(
        onPositionChanged: actualiserPositionLivreur,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        routeError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void actualiserPositionLivreur(geo.Position position) {
    if (!mounted) return;

    setState(() {
      positionGps = position;
    });

    verifierArrivee(position);

    final nouvellePosition = Geographic(
      lon: position.longitude,
      lat: position.latitude,
    );

    if (dernierePositionItineraire == null) {
      unawaited(chargerItineraireLivreur(nouvellePosition));
      return;
    }

    final distance = geo.Geolocator.distanceBetween(
      dernierePositionItineraire!.lat,
      dernierePositionItineraire!.lon,
      nouvellePosition.lat,
      nouvellePosition.lon,
    );

    // Recalcul après 100 mètres de déplacement.
    if (distance >= 100) {
      unawaited(chargerItineraireLivreur(nouvellePosition));
    }
  }

  Future<void> chargerItineraireLivreur(Geographic depart) async {
    if (!mounted) return;

    final currentRequest = ++requestId;
    dernierePositionItineraire = depart;

    setState(() {
      isLoading = true;
      routeError = null;
    });

    try {
      final resultat = await RoutingService.getRoute(
        startLongitude: depart.lon,
        startLatitude: depart.lat,
        endLongitude: client.lon,
        endLatitude: client.lat,
      );

      if (!mounted || currentRequest != requestId) return;

      setState(() {
        route = resultat;
        isLoading = false;
        routeError = null;
      });
    } catch (e) {
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        isLoading = false;
        routeError = 'Impossible de recalculer le trajet.';
      });

      debugPrint('Erreur itinéraire livreur : $e');
    }
  }

  void verifierArrivee(geo.Position position) {
    if (arriveeSignalee) return;

    final distance = geo.Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      client.lat,
      client.lon,
    );

    // Arrivée à moins de 30 mètres.
    if (distance <= 30) {
      arriveeSignalee = true;
      widget.onLivreurArrive?.call();
    }
  }

  // ==================================================
  // SELECTION D'ADRESSE
  // ==================================================

  /// Attend un court instant avant de lancer le géocodage.
  /// Cela évite plusieurs appels pendant les mouvements rapides de la carte.
  void programmerRechercheAdresse(Geographic position) {
    if (!isSelectionMode) return;

    selectionDebounce?.cancel();

    selectionDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      unawaited(rechercherAdresse(position));
    });
  }

  Future<void> rechercherAdresse(Geographic position) async {
    if (!isSelectionMode) return;

    final currentRequest = ++selectionRequestId;

    try {
      final adresse = await GeocodingService.reverseGeocode(
        latitude: position.lat,
        longitude: position.lon,
      );

      if (!mounted || currentRequest != selectionRequestId) return;

      widget.onLocationChanged?.call(adresse);

      if (routeError != null) {
        setState(() {
          routeError = null;
        });
      }
    } catch (e) {
      if (!mounted || currentRequest != selectionRequestId) return;

      setState(() {
        routeError = 'Impossible de retrouver cette adresse.';
      });

      debugPrint('Erreur de géocodage : $e');
    }
  }

  /// Récupère les coordonnées situées sous la pointe du repère central.
  void rechercherAdresseSousRepere(
    MapController controller,
    double largeur,
    double markerY,
  ) {
    if (!isSelectionMode) return;

    final position = controller.toLngLat(Offset(largeur / 2, markerY + 42));

    programmerRechercheAdresse(position);
  }

  // ==================================================
  // LIBERATION DES RESSOURCES
  // ==================================================

  @override
  void dispose() {
    simulationTimer?.cancel();
    selectionDebounce?.cancel();
    locationService.dispose();

    super.dispose();
  }

  // ==================================================
  // AFFICHAGE DE LA CARTE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final markerY = constraints.maxHeight * 0.25;

        return Stack(
          children: [
            Positioned.fill(
              child: MapLibreMap(
                options: MapOptions(
                  style: MapStyle.url(
                    'https://tiles.openfreemap.org/styles/liberty',
                  ),
                  initCamera: CameraUpdate.position(
                    center: restaurant,
                    zoom: 13,
                  ),
                ),

                onMapCreated: (controller) {
                  mapController = controller;

                  if (widget.cameraTarget != null) {
                    deplacerVers(widget.cameraTarget!);
                  }
                },

                // L'utilisateur touche directement la carte.
                onClick: (event) {
                  if (!isSelectionMode) return;
                  programmerRechercheAdresse(event.point);
                },

                // L'utilisateur déplace la carte sous le repère fixe.
                onCameraMoveEnd: (event) {
                  if (!isSelectionMode) return;

                  final controller = mapController;
                  if (controller == null) return;

                  rechercherAdresseSousRepere(
                    controller,
                    constraints.maxWidth,
                    markerY,
                  );
                },

                layers: <Layer<Feature<Geometry>>>[
                  if (!isSelectionMode && route != null)
                    PolylineLayer(
                      polylines: [
                        Feature(
                          geometry: LineString.from(
                            route!.coordinates
                                .map(
                                  (point) =>
                                      Geographic(lon: point[0], lat: point[1]),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                      color: const Expression.literal(Color(0xFF2E8B57)),
                      width: const Expression.literal(5),
                    ),

                  if (!isSelectionMode && !isDriverMode)
                    MarkerLayer(
                      points: [
                        const Feature(geometry: Point(restaurant)),
                        Feature(
                          geometry: Point(
                            Geographic(lon: client.lon, lat: client.lat),
                          ),
                        ),
                      ],
                      icon: const MarkerIcon.iconData(
                        Icons.location_on,
                        color: Colors.red,
                        size: 42,
                      ),
                      textField: const Expression.literal(''),
                    ),

                  if (!isSelectionMode && isDriverMode)
                    MarkerLayer(
                      points: [
                        Feature(
                          geometry: Point(
                            Geographic(lon: client.lon, lat: client.lat),
                          ),
                        ),
                      ],
                      icon: const MarkerIcon.iconData(
                        Icons.location_on,
                        color: Colors.red,
                        size: 42,
                      ),
                      textField: const Expression.literal(''),
                    ),

                  if (!isSelectionMode && positionLivreur != null)
                    MarkerLayer(
                      points: [Feature(geometry: Point(positionLivreur!))],
                      icon: const MarkerIcon.iconData(
                        Icons.delivery_dining,
                        color: Color(0xFF145738),
                        size: 45,
                      ),
                      textField: const Expression.literal(''),
                    ),
                ],
              ),
            ),

            // Repère central fixe du mode sélection d'adresse.
            if (isSelectionMode)
              Positioned(
                top: markerY,
                left: 0,
                right: 0,
                child: const IgnorePointer(
                  child: Icon(
                    Icons.location_on,
                    size: 45,
                    color: Color(0xFF145738),
                  ),
                ),
              ),

            // Chargement de l'itinéraire.
            if (!isSelectionMode && isLoading)
              const Positioned(
                top: 12,
                left: 12,
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Text('Actualisation de l’itinéraire...'),
                  ),
                ),
              ),

            // Informations de trajet.
            if (!isSelectionMode && route != null)
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delivery_dining,
                          color: Color(0xFF145738),
                          size: 27,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                !isDriverMode && progression >= 1
                                    ? 'Le livreur est arrivé !'
                                    : isDriverMode
                                    ? 'Votre livreur est en déplacement'
                                    : 'Votre livreur est en route',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                !isDriverMode && progression >= 1
                                    ? 'Livraison à destination'
                                    : '$distanceLabel restants • '
                                          '$minutesRestantes min environ',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Erreurs.
            if (routeError != null)
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(routeError!),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
