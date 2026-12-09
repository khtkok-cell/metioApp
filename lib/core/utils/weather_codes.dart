import 'package:material_ui/material_ui.dart';

/// Grandes familles de météo, utilisées pour l'icône et le dégradé de fond.
enum WeatherType {
  clear,
  cloudy,
  fog,
  rain,
  snow,
  storm;

  /// Convertit un code WMO (Open-Meteo) en famille de météo.
  static WeatherType fromCode(int code) {
    if (code == 0 || code == 1) return WeatherType.clear;
    if (code == 2 || code == 3) return WeatherType.cloudy;
    if (code == 45 || code == 48) return WeatherType.fog;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return WeatherType.rain;
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return WeatherType.snow;
    }
    if (code >= 95) return WeatherType.storm;
    return WeatherType.cloudy;
  }

  /// Icône Material correspondant à la famille et au moment de la journée.
  IconData icon({required bool isDay}) => switch (this) {
    WeatherType.clear =>
      isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    WeatherType.cloudy => isDay ? Icons.wb_cloudy_rounded : Icons.cloud_rounded,
    WeatherType.fog => Icons.foggy,
    WeatherType.rain => Icons.grain,
    WeatherType.snow => Icons.ac_unit_rounded,
    WeatherType.storm => Icons.thunderstorm_rounded,
  };

  /// Couleur d'accent de l'icône.
  Color iconColor({required bool isDay}) => switch (this) {
    WeatherType.clear =>
      isDay ? const Color(0xFFFFE082) : const Color(0xFFFFF3C4),
    _ => Colors.white,
  };
}

/// Libellés français des codes météo WMO.
class WeatherCodes {
  WeatherCodes._();

  static const Map<int, String> _labels = {
    0: 'Ciel dégagé',
    1: 'Plutôt dégagé',
    2: 'Partiellement nuageux',
    3: 'Couvert',
    45: 'Brouillard',
    48: 'Brouillard givrant',
    51: 'Bruine légère',
    53: 'Bruine',
    55: 'Bruine dense',
    56: 'Bruine verglaçante',
    57: 'Bruine verglaçante dense',
    61: 'Pluie faible',
    63: 'Pluie modérée',
    65: 'Pluie forte',
    66: 'Pluie verglaçante',
    67: 'Pluie verglaçante forte',
    71: 'Neige faible',
    73: 'Neige modérée',
    75: 'Neige forte',
    77: 'Grains de neige',
    80: 'Averses faibles',
    81: 'Averses',
    82: 'Averses violentes',
    85: 'Averses de neige',
    86: 'Fortes averses de neige',
    95: 'Orage',
    96: 'Orage avec grêle',
    99: 'Orage violent avec grêle',
  };

  static String label(int code) => _labels[code] ?? 'Conditions inconnues';
}
