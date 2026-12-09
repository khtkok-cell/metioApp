import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/units.dart';
import '../models/weather_data.dart';

/// Persistance locale : favoris, préférences, dernière ville, cache météo.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kFavorites = 'favorites';
  static const _kTemperatureUnit = 'temperature_unit';
  static const _kWindUnit = 'wind_unit';
  static const _kThemeMode = 'theme_mode';
  static const _kLastCity = 'last_city';
  static const _kWeatherPrefix = 'weather_cache_';

  // ---------- Favoris ----------
  List<City> readFavorites() {
    final raw = _prefs.getStringList(_kFavorites) ?? const <String>[];
    return raw
        .map((s) => City.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveFavorites(List<City> cities) => _prefs.setStringList(
    _kFavorites,
    cities.map((c) => jsonEncode(c.toJson())).toList(),
  );

  // ---------- Préférences ----------
  TemperatureUnit readTemperatureUnit() =>
      TemperatureUnit.values.asNameMap()[_prefs.getString(_kTemperatureUnit)] ??
      TemperatureUnit.celsius;

  Future<void> saveTemperatureUnit(TemperatureUnit unit) =>
      _prefs.setString(_kTemperatureUnit, unit.name);

  WindSpeedUnit readWindSpeedUnit() =>
      WindSpeedUnit.values.asNameMap()[_prefs.getString(_kWindUnit)] ??
      WindSpeedUnit.kmh;

  Future<void> saveWindSpeedUnit(WindSpeedUnit unit) =>
      _prefs.setString(_kWindUnit, unit.name);

  ThemeMode readThemeMode() =>
      ThemeMode.values.asNameMap()[_prefs.getString(_kThemeMode)] ??
      ThemeMode.system;

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_kThemeMode, mode.name);
  // ---------- Dernière ville consultée ----------
  City? readLastCity() {
    final raw = _prefs.getString(_kLastCity);
    if (raw == null) return null;
    return City.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveLastCity(City city) =>
      _prefs.setString(_kLastCity, jsonEncode(city.toJson()));

  // ---------- Cache météo (mode hors-ligne) ----------
  Future<void> saveWeatherCache(City city, Map<String, dynamic> rawJson) =>
      _prefs.setString(
        '$_kWeatherPrefix${city.id}',
        jsonEncode({
          'fetchedAt': DateTime.now().toIso8601String(),
          'raw': rawJson,
        }),
      );

  /// Renvoie la dernière météo connue de la ville, ou null si absente/corrompue.
  WeatherData? readWeatherCache(City city) {
    final text = _prefs.getString('$_kWeatherPrefix${city.id}');
    if (text == null) return null;
    try {
      final map = jsonDecode(text) as Map<String, dynamic>;
      return WeatherData.fromJson(
        map['raw'] as Map<String, dynamic>,
        fetchedAt: DateTime.parse(map['fetchedAt'] as String),
      );
    } catch (_) {
      return null; // cache illisible : on l'ignore
    }
  }
}
