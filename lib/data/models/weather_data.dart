import 'dart:math' as math;

// L'API fournit l'heure civile de la ville sans décalage horaire dans le texte.
// Le marqueur UTC conserve ces heures pour l'affichage et les comparaisons,
// indépendamment des changements d'heure du téléphone.
DateTime _cityTime(String value) =>
    DateTime.parse('${value.contains('T') ? value : '${value}T00:00'}Z');

DateTime? _solarTime(dynamic values, int index) {
  final value = (values as List<dynamic>)[index] as String?;
  return value == null ? null : _cityTime(value);
}

// ---------- Fonctions utilitaires de lecture sécurisée du JSON ----------

/// Lit le nombre à l'index [i] d'une liste JSON, ou 0 si la valeur est null.
double _d(dynamic list, int i) =>
    ((list as List<dynamic>)[i] as num?)?.toDouble() ?? 0.0;

/// Idem pour un entier.
int _i(dynamic list, int i) =>
    ((list as List<dynamic>)[i] as num?)?.round() ?? 0;

// ---------- Météo actuelle ----------

class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDirection,
    required this.weatherCode,
    required this.isDay,
    required this.uvIndex,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
  });

  final DateTime time;
  final double temperature; // °C
  final double apparentTemperature; // °C
  final int humidity; // %
  final double pressure; // hPa
  final double windSpeed; // km/h
  final double windDirection; // degrés
  final int weatherCode; // code WMO
  final bool isDay;
  final double uvIndex;
  final double visibility; // mètres
  final DateTime? sunrise;
  final DateTime? sunset;

  /// Vrai dans l'heure qui précède ou suit le lever/coucher du soleil.
  bool get isTwilight {
    const margin = Duration(hours: 1);
    return [sunrise, sunset].whereType<DateTime>().any(
      (event) => time.difference(event).abs() < margin,
    );
  }
}

// ---------- Prévision horaire ----------

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.isDay,
  });

  final DateTime time;
  final double temperature;
  final int weatherCode;
  final int precipitationProbability; // %
  final bool isDay;
}

// ---------- Prévision journalière ----------

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.temperatureMax,
    required this.temperatureMin,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.uvIndexMax,
    required this.sunrise,
    required this.sunset,
  });

  final DateTime date;
  final double temperatureMax;
  final double temperatureMin;
  final int weatherCode;
  final int precipitationProbability;
  final double uvIndexMax;
  final DateTime? sunrise;
  final DateTime? sunset;
}

// ---------- Ensemble des données météo d'une ville ----------

class WeatherData {
  const WeatherData({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
  });

  final CurrentWeather current;
  final List<HourlyForecast> hourly; // 24 prochaines heures
  final List<DailyForecast> daily; // 7 jours
  final DateTime fetchedAt; // date de récupération (cache)

  /// Transforme la réponse JSON brute d'Open-Meteo en objets Dart typés.
  factory WeatherData.fromJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final cur = json['current'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final hourTimes = hourly['time'] as List<dynamic>;
    final dayTimes = daily['time'] as List<dynamic>;
    if (hourTimes.isEmpty || dayTimes.isEmpty) {
      throw const FormatException('Prévisions manquantes.');
    }

    // Les valeurs "UV" et "visibilité" n'existent qu'en horaire :
    // on retrouve l'index de l'heure courante ("2026-12-02T14").
    final currentTimeText = cur['time'] as String;
    final hourKey = currentTimeText.substring(0, 13);
    var start = hourTimes.indexWhere((t) => (t as String).startsWith(hourKey));
    if (start < 0) start = 0;

    final current = CurrentWeather(
      time: _cityTime(currentTimeText),
      temperature: (cur['temperature_2m'] as num).toDouble(),
      apparentTemperature: (cur['apparent_temperature'] as num).toDouble(),
      humidity: (cur['relative_humidity_2m'] as num).round(),
      pressure: (cur['pressure_msl'] as num).toDouble(),
      windSpeed: (cur['wind_speed_10m'] as num).toDouble(),
      windDirection: (cur['wind_direction_10m'] as num).toDouble(),
      weatherCode: (cur['weather_code'] as num).toInt(),
      isDay: (cur['is_day'] as num).toInt() == 1,
      uvIndex: _d(hourly['uv_index'], start),
      visibility: _d(hourly['visibility'], start),
      sunrise: _solarTime(daily['sunrise'], 0),
      sunset: _solarTime(daily['sunset'], 0),
    );

    final end = math.min(start + 24, hourTimes.length);
    final hourlyList = <HourlyForecast>[
      for (var i = start; i < end; i++)
        HourlyForecast(
          time: _cityTime(hourTimes[i] as String),
          temperature: _d(hourly['temperature_2m'], i),
          weatherCode: _i(hourly['weather_code'], i),
          precipitationProbability: _i(hourly['precipitation_probability'], i),
          isDay: _i(hourly['is_day'], i) == 1,
        ),
    ];

    final dailyList = <DailyForecast>[
      for (var i = 0; i < dayTimes.length; i++)
        DailyForecast(
          date: _cityTime(dayTimes[i] as String),
          temperatureMax: _d(daily['temperature_2m_max'], i),
          temperatureMin: _d(daily['temperature_2m_min'], i),
          weatherCode: _i(daily['weather_code'], i),
          precipitationProbability: _i(
            daily['precipitation_probability_max'],
            i,
          ),
          uvIndexMax: _d(daily['uv_index_max'], i),
          sunrise: _solarTime(daily['sunrise'], i),
          sunset: _solarTime(daily['sunset'], i),
        ),
    ];

    return WeatherData(
      current: current,
      hourly: hourlyList,
      daily: dailyList,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }
}
