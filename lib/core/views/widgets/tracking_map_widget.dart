import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/services/routing_service.dart';

class TrackingMapWidget extends StatefulWidget {
  final VoidCallback? onLivreurArrive;
  final AddressResult? destination;
  final ValueChanged<AddressResult>? onLocationChanged;

  const TrackingMapWidget({
    super.key,
    this.destination,
    this.onLocationChanged,
    this.onLivreurArrive,
  });

  @override
  State<TrackingMapWidget> createState() => _TrackingMapWidgetState();
}

class _TrackingMapWidgetState extends State<TrackingMapWidget> {
  RouteResult? route;
  String? routeError;
  bool isLoading = true;

  MapController? mapController;
  int requestId = 0;

  Timer? simulationTimer;
  double progression = 0;

  static const Geographic restaurant = Geographic(lon: 1.2150, lat: 6.1350);

  Geographic get client {
    return Geographic(
      lon: widget.destination?.longitude ?? 1.2300,
      lat: widget.destination?.latitude ?? 6.1280,
    );
  }

  bool get isSelectionMode => widget.onLocationChanged != null;

  Geographic? get positionLivreur {
    if (route == null || route!.coordinates.isEmpty) return null;

    final lastIndex = route!.coordinates.length - 1;
    final index = (progression * lastIndex).round().clamp(0, lastIndex);

    return Geographic(
      lon: route!.coordinates[index][0],
      lat: route!.coordinates[index][1],
    );
  }

  double get distanceRestante {
    if (route == null) return 0;
    return route!.distance * (1 - progression);
  }

  int get minutesRestantes {
    if (route == null) return 0;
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

    if (!isSelectionMode) {
      chargerItineraire();
    } else {
      isLoading = false;
    }
  }

  @override
  void didUpdateWidget(covariant TrackingMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!isSelectionMode &&
        (oldWidget.destination?.latitude != widget.destination?.latitude ||
            oldWidget.destination?.longitude !=
                widget.destination?.longitude)) {
      chargerItineraire();
    }
  }

  Future<void> rechercherAdresseDuCentre(Geographic position) async {
    if (!isSelectionMode) return;

    final currentRequest = ++requestId;

    try {
      final adresse = await GeocodingService.reverseGeocode(
        latitude: position.lat,
        longitude: position.lon,
      );

      if (!mounted || currentRequest != requestId) return;

      widget.onLocationChanged?.call(adresse);

      setState(() {
        routeError = null;
      });
    } catch (e) {
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        routeError = 'Impossible de retrouver cette adresse.';
      });

      debugPrint('Erreur de géocodage : $e');
    }
  }

  Future<void> chargerItineraire() async {
    simulationTimer?.cancel();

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

      if (!mounted) return;

      setState(() {
        route = resultat;
        isLoading = false;
      });

      demarrerSimulation();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        routeError = 'Impossible de calculer le trajet.';
        isLoading = false;
      });
    }
  }

  void demarrerSimulation() {
    simulationTimer?.cancel();

    if (route == null || route!.coordinates.length < 2) return;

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

          widget.onLivreurArrive?.call();
        }
      });
    });
  }

  @override
  void dispose() {
    simulationTimer?.cancel();
    super.dispose();
  }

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
                },
                onCameraMoveEnd: (event) {
                  if (!isSelectionMode) return;

                  final controller = mapController;
                  if (controller == null) return;

                  final position = controller.toLngLat(
                    Offset(constraints.maxWidth / 2, markerY + 42),
                  );

                  rechercherAdresseDuCentre(position);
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

                  if (!isSelectionMode)
                    MarkerLayer(
                      points: [
                        const Feature(geometry: Point(restaurant)),
                        Feature(geometry: Point(client)),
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

            if (!isSelectionMode && isLoading)
              const Positioned(
                top: 12,
                left: 12,
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Text('Calcul de l’itinéraire...'),
                  ),
                ),
              ),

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
                                progression >= 1
                                    ? 'Le livreur est arrivé !'
                                    : 'Votre livreur est en route',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                progression >= 1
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
