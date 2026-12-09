import 'package:material_ui/material_ui.dart';

import '../core/utils/unit_formatter.dart';
import '../data/models/units.dart';
import '../data/services/storage_service.dart';

/// Préférences utilisateur : unités et thème. Chaque changement est
/// immédiatement sauvegardé puis diffusé aux widgets abonnés.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage)
    : _temperatureUnit = _storage.readTemperatureUnit(),
      _windSpeedUnit = _storage.readWindSpeedUnit(),
      _themeMode = _storage.readThemeMode();

  final StorageService _storage;

  TemperatureUnit _temperatureUnit;
  WindSpeedUnit _windSpeedUnit;
  ThemeMode _themeMode;

  TemperatureUnit get temperatureUnit => _temperatureUnit;
  WindSpeedUnit get windSpeedUnit => _windSpeedUnit;
  ThemeMode get themeMode => _themeMode;

  UnitFormatter get formatter => UnitFormatter(
    temperatureUnit: _temperatureUnit,
    windSpeedUnit: _windSpeedUnit,
  );

  Future<void> setTemperatureUnit(TemperatureUnit unit) async {
    if (unit == _temperatureUnit) return;
    _temperatureUnit = unit;
    notifyListeners(); // l'interface se met à jour tout de suite
    await _storage.saveTemperatureUnit(unit);
  }

  Future<void> setWindSpeedUnit(WindSpeedUnit unit) async {
    if (unit == _windSpeedUnit) return;
    _windSpeedUnit = unit;
    notifyListeners();
    await _storage.saveWindSpeedUnit(unit);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }
}
