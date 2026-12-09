import 'package:flutter/foundation.dart';

import '../core/errors/app_exceptions.dart';
import '../data/models/city.dart';
import '../data/models/weather_data.dart';
import '../data/repositories/weather_repository.dart';
import '../data/services/location_service.dart';
import '../data/services/storage_service.dart';

enum WeatherStatus { initial, loading, success, error }

/// Cerveau de l'écran principal : ville courante, données, état de chargement.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    required this._repository,
    required this._locationService,
    required this._storage,
  });

  final WeatherRepository _repository;
  final LocationService _locationService;
  final StorageService _storage;

  WeatherStatus _status = WeatherStatus.initial;
  City? _city;
  WeatherData? _data;
  AppException? _error;
  bool _fromCache = false;
  bool _isUsingGps = false;
  bool _retryWithGps = false;
  int _requestId = 0; // protège contre les réponses "périmées"

  WeatherStatus get status => _status;
  City? get city => _city;
  WeatherData? get data => _data;
  AppException? get error => _error;
  bool get fromCache => _fromCache;
  bool get isUsingGps => _isUsingGps;

  /// Au démarrage : dernière ville connue, sinon position GPS.
  Future<void> init() async {
    final last = _storage.readLastCity();
    if (last != null) {
      await selectCity(last);
    } else {
      await loadFromGps();
    }
  }

  /// Affiche la météo d'une ville choisie (recherche ou favori).
  Future<void> selectCity(City city, {bool gps = false}) async {
    _city = city;
    _isUsingGps = gps;
    _retryWithGps = false;
    _data = null;
    _fromCache = false;
    await _load();
  }

  /// Localise l'utilisateur puis charge la météo de sa ville.
  Future<void> loadFromGps() async {
    final requestId = ++_requestId;
    _retryWithGps = true;
    _status = WeatherStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final position = await _locationService.getCurrentPosition();
      if (requestId != _requestId) return;
      final city = await _locationService.resolveCity(position);
      if (requestId != _requestId) return;
      await selectCity(city, gps: true);
    } catch (e) {
      if (requestId != _requestId) return;
      _error = e is AppException ? e : const UnknownException();
      _status = WeatherStatus.error;
      notifyListeners();
    }
  }

  /// Pull-to-refresh : garde les données affichées pendant la mise à jour.
  Future<void> refresh() => _load(showLoader: false);

  /// Bouton « Réessayer » de l'écran d'erreur.
  Future<void> retry() => _retryWithGps ? loadFromGps() : _load();

  Future<void> openLocationSettings() async {
    final e = _error;
    if (e != null) await _locationService.openRelevantSettings(e);
  }

  Future<void> _load({bool showLoader = true}) async {
    final city = _city;
    if (city == null) return;

    final requestId = ++_requestId;
    if (showLoader) {
      _status = WeatherStatus.loading;
      _error = null;
      notifyListeners();
    }

    try {
      final result = await _repository.getWeather(city);
      if (requestId != _requestId) return; // une requête plus récente existe
      await _storage.saveLastCity(city);
      if (requestId != _requestId) return;
      _data = result.data;
      _fromCache = result.fromCache;
      _error = null;
      _status = WeatherStatus.success;
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      _error = e;
      _status = WeatherStatus.error;
    } catch (_) {
      if (requestId != _requestId) return;
      _error = const UnknownException();
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }
}
