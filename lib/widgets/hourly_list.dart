import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/utils/unit_formatter.dart';
import '../data/models/weather_data.dart';
import 'glass_card.dart';
import 'weather_icon.dart';

/// Liste horizontale défilante des prochaines heures.
class HourlyList extends StatelessWidget {
  const HourlyList({super.key, required this.hours, required this.formatter});

  final List<HourlyForecast> hours;
  final UnitFormatter formatter;
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'Prévisions horaires',
      icon: Icons.schedule,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SizedBox(
        height: 118,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: hours.length,
          separatorBuilder: (_, _) => const SizedBox(width: 18),
          itemBuilder: (context, index) {
            final hour = hours[index];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  index == 0
                      ? 'Maint.'
                      : '${DateFormat('HH').format(hour.time)}h',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                WeatherIcon(code: hour.weatherCode, isDay: hour.isDay),
                const SizedBox(height: 6),
                Text(
                  formatter.temperature(hour.temperature),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Probabilité de pluie affichée seulement si elle est notable.
                Text(
                  hour.precipitationProbability >= 10
                      ? '${hour.precipitationProbability}%'
                      : '',
                  style: const TextStyle(
                    color: Color(0xFF9BD7FF),
                    fontSize: 12,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
