import 'package:material_ui/material_ui.dart';

import '../../data/models/weather_data.dart';
import '../utils/weather_codes.dart';

/// Dégradés de fond dynamiques selon la météo et le moment de la journée.
/// Chaque dégradé a TOUJOURS 3 couleurs : indispensable pour qu'un
/// AnimatedContainer puisse passer en douceur de l'un à l'autre.
class WeatherGradients {
  WeatherGradients._();

  static const LinearGradient neutral = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4B79A1), Color(0xFF3A6073), Color(0xFF283E51)],
  );

  static const _twilight = [
    Color(0xFFFF9966),
    Color(0xFFFF5E62),
    Color(0xFF6A3093),
  ];

  static const Map<WeatherType, List<Color>> _day = {
    WeatherType.clear: [
      Color(0xFF56CCF2),
      Color(0xFF2F80ED),
      Color(0xFF1C5BB8),
    ],
    WeatherType.cloudy: [
      Color(0xFF8E9EAB),
      Color(0xFF6C7A89),
      Color(0xFF4B5563),
    ],
    WeatherType.fog: [Color(0xFFB0BEC5), Color(0xFF90A4AE), Color(0xFF607D8B)],
    WeatherType.rain: [Color(0xFF4B6CB7), Color(0xFF3A506B), Color(0xFF182848)],
    WeatherType.snow: [Color(0xFF83A4D4), Color(0xFF6C8EBF), Color(0xFF4F6D9A)],
    WeatherType.storm: [
      Color(0xFF373B44),
      Color(0xFF2C3E50),
      Color(0xFF141E30),
    ],
  };

  static const Map<WeatherType, List<Color>> _night = {
    WeatherType.clear: [
      Color(0xFF0F2027),
      Color(0xFF203A43),
      Color(0xFF2C5364),
    ],
    WeatherType.cloudy: [
      Color(0xFF232526),
      Color(0xFF2F3A44),
      Color(0xFF414345),
    ],
    WeatherType.fog: [Color(0xFF2C3E50), Color(0xFF3B4A5A), Color(0xFF485563)],
    WeatherType.rain: [Color(0xFF141E30), Color(0xFF1F2A44), Color(0xFF243B55)],
    WeatherType.snow: [Color(0xFF2B3A55), Color(0xFF3E5073), Color(0xFF4A6491)],
    WeatherType.storm: [
      Color(0xFF000000),
      Color(0xFF141E30),
      Color(0xFF243B55),
    ],
  };

  /// Choisit le dégradé : nuit > crépuscule (ciel dégagé/nuageux) > jour.
  static LinearGradient forWeather(
    CurrentWeather current, {
    required bool darkMode,
  }) {
    final type = WeatherType.fromCode(current.weatherCode);

    List<Color> colors;
    if (!current.isDay) {
      colors = _night[type]!;
    } else if (current.isTwilight &&
        (type == WeatherType.clear || type == WeatherType.cloudy)) {
      colors = _twilight;
    } else {
      colors = _day[type]!;
    }

    // En mode sombre, on assombrit légèrement le dégradé.
    if (darkMode) {
      colors = [for (final c in colors) Color.lerp(c, Colors.black, 0.25)!];
    }

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
    );
  }
}
