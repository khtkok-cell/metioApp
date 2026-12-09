import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Point d'accès unique à la configuration de l'application.
/// Toutes les valeurs proviennent du fichier .env chargé dans main().
class Env {
  Env._(); // constructeur privé : la classe n'est jamais instanciée

  // Si dotenv n'est pas initialisé (ex. : tests unitaires), on renvoie le défaut.
  static String _read(String key, String fallback) {
    if (!dotenv.isInitialized) return fallback;
    final value = dotenv.maybeGet(key);
    return (value == null || value.isEmpty) ? fallback : value;
  }

  static String get weatherBaseUrl =>
      _read('OPEN_METEO_BASE_URL', 'https://api.open-meteo.com');

  static String get geocodingBaseUrl =>
      _read('GEOCODING_BASE_URL', 'https://geocoding-api.open-meteo.com');

  static Duration get timeout =>
      Duration(seconds: int.tryParse(_read('API_TIMEOUT_SECONDS', '10')) ?? 10);

  /// Clé facultative (OpenWeatherMap). Vide avec Open-Meteo.
  static String get openWeatherKey => _read('OPENWEATHER_API_KEY', '');
}
