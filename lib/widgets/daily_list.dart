import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/utils/unit_formatter.dart';
import '../data/models/weather_data.dart';
import 'glass_card.dart';
import 'weather_icon.dart';

/// Prévisions sur 7 jours avec barre d'amplitude thermique.
class DailyList extends StatelessWidget {
  const DailyList({super.key, required this.days, required this.formatter});

  final List<DailyForecast> days;
  final UnitFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final weekMin = days.map((d) => d.temperatureMin).reduce(math.min);
    final weekMax = days.map((d) => d.temperatureMax).reduce(math.max);
    final range = math.max(weekMax - weekMin, 1.0);

    return GlassCard(
      title: 'Prévisions sur ${days.length} jours',
      icon: Icons.calendar_month,
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++)
            _DayRow(
              day: days[i],
              isToday: i == 0,
              formatter: formatter,
              left: (((days[i].temperatureMin - weekMin) / range) * 100)
                  .round(),
              width: math.max(
                8,
                (((days[i].temperatureMax - days[i].temperatureMin) / range) *
                        100)
                    .round(),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.isToday,
    required this.formatter,
    required this.left,
    required this.width,
  });

  final DailyForecast day;
  final bool isToday;
  final UnitFormatter formatter;
  final int left;
  final int width;

  @override
  Widget build(BuildContext context) {
    final name = isToday
        ? 'Aujourd’hui'
        : toBeginningOfSentenceCase(
            DateFormat('EEEE', 'fr_FR').format(day.date),
          );
    final right = math.max(0, 100 - left - width);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          WeatherIcon(code: day.weatherCode, isDay: true, size: 24),
          SizedBox(
            width: 38,
            child: Text(
              day.precipitationProbability >= 10
                  ? ' ${day.precipitationProbability}%'
                  : '',
              style: const TextStyle(color: Color(0xFF9BD7FF), fontSize: 11),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              formatter.temperature(day.temperatureMin),
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(3),
              ),
              // La barre colorée est placée grâce à des "flex" proportionnels.
              child: Row(
                children: [
                  if (left > 0) Spacer(flex: left),
                  Expanded(
                    flex: width,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE082),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  if (right > 0) Spacer(flex: right),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              formatter.temperature(day.temperatureMax),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
