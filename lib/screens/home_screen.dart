import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_exceptions.dart';
import '../core/theme/weather_gradients.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_list.dart';
import '../widgets/error_view.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/hourly_list.dart';
import '../widgets/offline_banner.dart';
import '../widgets/temperature_chart.dart';
import '../widgets/weather_details_grid.dart';
import '../widgets/weather_shimmer.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openSearch(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SearchScreen()));
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // watch : cet écran est reconstruit à chaque notifyListeners().
    final weather = context.watch<WeatherProvider>();
    final darkMode = Theme.of(context).brightness == Brightness.dark;

    final data = weather.data;
    final gradient = data == null
        ? WeatherGradients.neutral
        : WeatherGradients.forWeather(data.current, darkMode: darkMode);

    // AnimatedContainer anime le changement de dégradé (météo, heure).
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(gradient: gradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildAppBar(context, weather),
        body: SafeArea(child: _buildBody(context, weather)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WeatherProvider weather,
  ) {
    final city = weather.city;
    final favorites = context.watch<FavoritesProvider>();

    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (weather.isUsingGps) ...[
            const Icon(Icons.my_location, size: 16),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              city?.name ?? 'Météo',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      actions: [
        if (city != null)
          IconButton(
            tooltip: 'Ajouter aux favoris',
            icon: Icon(
              favorites.isFavorite(city) ? Icons.star : Icons.star_border,
            ),
            onPressed: () => favorites.toggle(city),
          ),
        IconButton(
          tooltip: 'Rechercher une ville',
          icon: const Icon(Icons.search),
          onPressed: () => _openSearch(context),
        ),
        IconButton(
          tooltip: 'Paramètres',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _openSettings(context),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider weather) {
    switch (weather.status) {
      case WeatherStatus.initial:
      case WeatherStatus.loading:
        return const WeatherShimmer();

      case WeatherStatus.error:
        return ErrorView(
          error: weather.error ?? const UnknownException(),
          onRetry: weather.retry,
          onSearch: () => _openSearch(context),
          onOpenSettings: weather.openLocationSettings,
        );

      case WeatherStatus.success:
        final data = weather.data!;
        // watch : l’écran est reconstruit quand les unités changent.
        final formatter = context.watch<SettingsProvider>().formatter;
        return RefreshIndicator(
          color: Theme.of(context).colorScheme.primary,
          onRefresh: weather.refresh, // Pull-to-Refresh
          child: ListView(
            // AlwaysScrollable : le geste fonctionne même si le contenu est court
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              if (weather.fromCache) OfflineBanner(fetchedAt: data.fetchedAt),
              FadeSlideIn(
                child: CurrentWeatherCard(data: data, formatter: formatter),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                index: 1,
                child: HourlyList(hours: data.hourly, formatter: formatter),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 2,
                child: TemperatureChart(
                  hours: data.hourly,
                  formatter: formatter,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 3,
                child: DailyList(days: data.daily, formatter: formatter),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 4,
                child: WeatherDetailsGrid(data: data, formatter: formatter),
              ),
            ],
          ),
        );
    }
  }
}
