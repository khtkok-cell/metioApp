import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart'
    hide LocationServiceDisabledException;

import '../../core/errors/app_exceptions.dart';
import '../models/city.dart';

/// Position GPS, permissions et géocodage inversé.
class LocationService {
  /// Vérifie le GPS et les permissions, puis lit la position.
  Future<Position> getCurrentPosition() async {
    // 1. Le service de localisation du téléphone est-il activé ?
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceDisabledException();
    }

    // 2. L'application a-t-elle la permission ? Sinon, on la demande.
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationPermissionDeniedException();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedException(permanent: true);
    }

    // 3. Lecture de la position (précision "low" : suffisante pour la météo
    //      et beaucoup plus rapide / économe en batterie).
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const TimeoutAppException();
    }
  }

  /// Géocodage inversé : coordonnées -> nom de ville.
  /// En cas d'échec, on garde les coordonnées avec le nom "Ma position".
  Future<City> resolveCity(Position position) async {
    try {
      final placemarks = await Geocoding()
          .placemarkFromCoordinates(position.latitude, position.longitude)
          .timeout(const Duration(seconds: 8));
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final name = [
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
        ].firstWhere((e) => e != null && e.isNotEmpty, orElse: () => null);
        return City(
          name: name ?? 'Ma position',
          latitude: position.latitude,
          longitude: position.longitude,
          country: p.country ?? '',
          region: p.administrativeArea ?? '',
        );
      }
    } catch (_) {
      // Le géocodage dépend de services Google : on ignore l'erreur.
    }
    return City(
      name: 'Ma position',
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  /// Ouvre l'écran de réglages adapté à l'erreur rencontrée.
  Future<void> openRelevantSettings(AppException error) async {
    if (error is LocationServiceDisabledException) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
