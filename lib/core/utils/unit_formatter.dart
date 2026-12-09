import '../../data/models/units.dart';

/// Convertit et formate les mesures selon les préférences de l'utilisateur.
/// Les données sont TOUJOURS stockées en unités métriques (°C, km/h) :
/// la conversion n'a lieu qu'à l'affichage.
class UnitFormatter {
  const UnitFormatter({
    this.temperatureUnit = TemperatureUnit.celsius,
    this.windSpeedUnit = WindSpeedUnit.kmh,
  });

  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windSpeedUnit;

  /// Convertit des °C vers l'unité choisie (valeur numérique).
  double convertTemperature(double celsius) =>
      temperatureUnit == TemperatureUnit.celsius
      ? celsius
      : celsius * 9 / 5 + 32;

  /// "19°" (arrondi, sans lettre d'unité pour alléger l'interface).
  String temperature(double celsius) =>
      '${convertTemperature(celsius).round()}°';

  /// "27.8 m/s" ou "100 km/h".
  String wind(double kmh) => windSpeedUnit == WindSpeedUnit.kmh
      ? '${kmh.round()} km/h'
      : '${(kmh / 3.6).toStringAsFixed(1)} m/s';

  /// "24.1 km" ou "800 m".
  static String visibility(double meters) => meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1)} km'
      : '${meters.round()} m';

  /// Direction cardinale (en français) à partir d'un angle en degrés.
  static String compass(double degrees) {
    const points = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return points[((degrees % 360) / 45).round() % 8];
  }

  /// Interprétation textuelle de l'indice UV.
  static String uvLabel(double uv) {
    if (uv < 3) return 'Faible';
    if (uv < 6) return 'Modéré';
    if (uv < 8) return 'Élevé';
    if (uv < 11) return 'Très élevé';
    return 'Extrême';
  }
}
