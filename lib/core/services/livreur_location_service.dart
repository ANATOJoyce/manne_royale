import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LivreurLocationService {
  StreamSubscription<Position>? _positionSubscription;

  /// Vérifie que le GPS est activé et que les autorisations sont accordées.
  Future<bool> verifierAutorisation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Veuillez activer le GPS de votre téléphone.');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Autorisation GPS refusée.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Autorisation GPS définitivement refusée. '
        'Veuillez l’activer dans les paramètres.',
      );
    }

    return true;
  }

  /// Récupère la position GPS actuelle du livreur.
  Future<Position> obtenirPositionActuelle() async {
    await verifierAutorisation();

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  /// Suit les déplacements du livreur en temps réel.
  Future<void> demarrerSuivi({
    required Function(Position position) onPositionChanged,
  }) async {
    await verifierAutorisation();

    await arreterSuivi();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: settings).listen(
          onPositionChanged,
          onError: (error) {
            debugPrint('Erreur de suivi GPS : $error');
          },
        );
  }

  /// Arrête le suivi GPS.
  Future<void> arreterSuivi() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  /// Libère les ressources du service.
  Future<void> dispose() async {
    await arreterSuivi();
  }
}
