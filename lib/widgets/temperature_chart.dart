import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/unit_formatter.dart';
import '../data/models/weather_data.dart';
import 'glass_card.dart';

/// Courbe d'évolution des températures sur les prochaines heures.
class TemperatureChart extends StatelessWidget {
  const TemperatureChart({
    super.key,
    required this.hours,
    required this.formatter,
  });

  final List<HourlyForecast> hours;
  final UnitFormatter formatter;

  @override
  Widget build(BuildContext context) {
    // Un point (x = index de l'heure, y = température convertie) par heure.
    final spots = <FlSpot>[
      for (var i = 0; i < hours.length; i++)
        FlSpot(
          i.toDouble(),
          formatter.convertTemperature(hours[i].temperature),
        ),
    ];
    final values = spots.map((s) => s.y);
    final minY = values.reduce(math.min).floorToDouble() - 2;
    final maxY = values.reduce(math.max).ceilToDouble() + 2;

    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return GlassCard(
      title: 'Évolution des températures',
      icon: Icons.show_chart,
      child: SizedBox(
        height: 180,
        child: LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: hidden,
              rightTitles: hidden,
              topTitles: hidden,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 4, // une étiquette toutes les 4 heures
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= hours.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        '${hours[index].time.hour}h',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => Colors.black54,
                getTooltipItems: (touched) => touched
                    .map(
                      (s) => LineTooltipItem(
                        '${s.y.round()}°',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Colors.white,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
