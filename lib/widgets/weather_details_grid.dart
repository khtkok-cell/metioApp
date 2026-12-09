import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/utils/unit_formatter.dart';
import '../data/models/weather_data.dart';
import 'glass_card.dart';

/// Grille des mesures détaillées (humidité, vent, pression, UV, etc.).
class WeatherDetailsGrid extends StatelessWidget {
  const WeatherDetailsGrid({
    super.key,
    required this.data,
    required this.formatter,
  });

  final WeatherData data;
  final UnitFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final c = data.current;
    final today = data.daily.first;
    final hm = DateFormat('HH:mm');
    String solarTime(DateTime? time) => time == null ? '—' : hm.format(time);

    final tiles = <_Tile>[
      _Tile(Icons.water_drop_outlined, 'Humidité', '${c.humidity} %'),
      _Tile(
        Icons.air,
        'Vent',
        formatter.wind(c.windSpeed),
        'Direction ${UnitFormatter.compass(c.windDirection)}',
      ),
      _Tile(Icons.compress, 'Pression', '${c.pressure.round()} hPa'),
      _Tile(
        Icons.wb_sunny_outlined,
        'Indice UV',
        c.uvIndex.toStringAsFixed(1),
        UnitFormatter.uvLabel(c.uvIndex),
      ),
      _Tile(
        Icons.visibility_outlined,
        'Visibilité',
        UnitFormatter.visibility(c.visibility),
      ),
      _Tile(
        Icons.umbrella_outlined,
        'Précipitations',
        '${today.precipitationProbability} %',
        'Probabilité aujourd’hui',
      ),
      _Tile(Icons.wb_twilight, 'Lever du soleil', solarTime(c.sunrise)),
      _Tile(
        Icons.nights_stay_outlined,
        'Coucher du soleil',
        solarTime(c.sunset),
      ),
    ];
    return GridView.builder(
      shrinkWrap: true, // la grille prend sa hauteur réelle dans le ListView
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 112,
      ),
      itemBuilder: (context, i) {
        final t = tiles[i];
        return GlassCard(
          title: t.label,
          icon: t.icon,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (t.hint != null)
                Text(
                  t.hint!,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Tile {
  const _Tile(this.icon, this.label, this.value, [this.hint]);

  final IconData icon;
  final String label;
  final String value;
  final String? hint;
}
