import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/weather_repository.dart';
import 'data/services/geocoding_service.dart';
import 'data/services/location_service.dart';
import 'data/services/storage_service.dart';
import 'data/services/weather_service.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';

class MeteoApp extends StatelessWidget {
  const MeteoApp({super.key, required this.storage});
  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    // MultiProvider : on déclare ici, une seule fois, tous les objets partagés.
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        Provider<GeocodingService>(create: (_) => GeocodingService()),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            repository: WeatherRepository(WeatherService(), storage),
            locationService: LocationService(),
            storage: storage,
          )..init(), // lance le premier chargement
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Météo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
