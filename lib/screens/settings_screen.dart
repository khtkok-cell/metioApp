import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/models/units.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle('Apparence'),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('Système')),
              ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Température'),
          SegmentedButton<TemperatureUnit>(
            segments: const [
              ButtonSegment(value: TemperatureUnit.celsius, label: Text('°C')),
              ButtonSegment(
                value: TemperatureUnit.fahrenheit,
                label: Text('°F'),
              ),
            ],
            selected: {settings.temperatureUnit},
            onSelectionChanged: (s) => settings.setTemperatureUnit(s.first),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Vitesse du vent'),
          SegmentedButton<WindSpeedUnit>(
            segments: const [
              ButtonSegment(value: WindSpeedUnit.kmh, label: Text('km/h')),
              ButtonSegment(value: WindSpeedUnit.ms, label: Text('m/s')),
            ],
            selected: {settings.windSpeedUnit},
            onSelectionChanged: (s) => settings.setWindSpeedUnit(s.first),
          ),
          const SizedBox(height: 32),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('À propos'),
            subtitle: Text(
              'Données météo : Open-Meteo.com (licence CC BY 4.0)',
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
