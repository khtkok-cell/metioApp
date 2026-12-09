import 'package:material_ui/material_ui.dart';

import '../core/utils/unit_formatter.dart';
import '../core/utils/weather_codes.dart';
import '../data/models/weather_data.dart';
import 'weather_icon.dart';

/// Bloc principal : icône animée, température, condition, ressenti, max/min.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.data,
    required this.formatter,
  });

  final WeatherData data;
  final UnitFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final current = data.current;
    final today = data.daily.first;

    return Column(
      children: [
        AnimatedWeatherIcon(code: current.weatherCode, isDay: current.isDay),
        const SizedBox(height: 8),
        // La température "défile" jusqu'à sa valeur finale.
        TweenAnimationBuilder<double>(
          tween: Tween(
            begin: 0,
            end: formatter.convertTemperature(current.temperature),
          ),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => Text(
            '${value.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 96,
              fontWeight: FontWeight.w200,
              height: 1.05,
            ),
          ),
        ),
        Text(
          WeatherCodes.label(current.weatherCode),
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
        const SizedBox(height: 6),
        Text(
          'Ressenti ${formatter.temperature(current.apparentTemperature)}'
          ' · Max ${formatter.temperature(today.temperatureMax)}'
          ' · Min ${formatter.temperature(today.temperatureMin)}',
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
      ],
    );
  }
}
