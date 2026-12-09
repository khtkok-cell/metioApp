import '../../core/config/env.dart';
import 'api_client.dart';

/// Interroge l'API de prévisions Open-Meteo.
class WeatherService {
  WeatherService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  /// Renvoie le JSON brut (le repository le met en cache puis le parse).
  Future<Map<String, dynamic>> fetchRaw(double latitude, double longitude) {
    final uri = Uri.parse(Env.weatherBaseUrl).replace(
      path: '/v1/forecast',
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'is_day,weather_code,pressure_msl,wind_speed_10m,wind_direction_10m',
        'hourly':
            'temperature_2m,weather_code,precipitation_probability,'
            'is_day,uv_index,visibility',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,'
            'sunrise,sunset,uv_index_max,precipitation_probability_max',
        'timezone': 'auto', // heure locale de la ville demandée
        'forecast_days': '7',
      },
    );
    return _api.getJson(uri);
  }
}
