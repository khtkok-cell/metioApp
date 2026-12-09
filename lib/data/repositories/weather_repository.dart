import '../../core/errors/app_exceptions.dart';
import '../models/city.dart';
import '../models/weather_data.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

/// Résultat d'une récupération : les données + leur provenance.
class WeatherResult {
  const WeatherResult(this.data, {required this.fromCache});

  final WeatherData data;
  final bool fromCache;
}

/// Stratégie "réseau d'abord, cache en secours".
class WeatherRepository {
  WeatherRepository(this._service, this._storage);

  final WeatherService _service;
  final StorageService _storage;

  Future<WeatherResult> getWeather(City city) async {
    try {
      final raw = await _service.fetchRaw(city.latitude, city.longitude);
      final data = WeatherData.fromJson(
        raw,
      ); // peut lever TypeError/FormatException
      await _storage.saveWeatherCache(city, raw);
      return WeatherResult(data, fromCache: false);
    } on AppException catch (error) {
      // Seules les pannes réseau/serveur justifient le recours au cache.
      final isNetworkProblem =
          error is NoConnectionException ||
          error is TimeoutAppException ||
          error is ServerException;
      final cached = _storage.readWeatherCache(city);
      if (isNetworkProblem && cached != null) {
        return WeatherResult(cached, fromCache: true);
      }
      rethrow;
    } on TypeError {
      throw const UnknownException('Données météo illisibles.');
    } on FormatException {
      throw const UnknownException('Données météo illisibles.');
    } on RangeError {
      throw const UnknownException('Données météo incomplètes.');
    }
  }
}
