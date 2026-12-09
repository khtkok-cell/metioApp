import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_exceptions.dart';
import '../data/models/city.dart';
import '../data/services/geocoding_service.dart';
import '../providers/favorites_provider.dart';
import '../providers/weather_provider.dart';

/// Recherche de villes avec autocomplétion + liste des favoris.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  List<City> _results = const [];
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Anti-rebond : on attend 400 ms sans frappe avant d'interroger l'API.
  void _onChanged(String value) {
    _debounce?.cancel();
    _requestId++;
    final text = value.trim();
    setState(() {
      _query = text;
      _results = const [];
      _message = null;
      _loading = text.length >= 2;
    });
    if (text.length >= 2) {
      _debounce = Timer(const Duration(milliseconds: 400), () => _search(text));
    }
  }

  Future<void> _search(String query) async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _message = null;
    });
    final service = context.read<GeocodingService>(); // lu avant l'await
    try {
      final results = await service.searchCities(query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = results;
        _loading = false;
        _message = results.isEmpty
            ? 'Aucune ville trouvée pour « $query ».'
            : null;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = const [];
        _loading = false;
        _message = e is AppException
            ? e.message
            : const UnknownException().message;
      });
    }
  }

  void _select(City city) {
    context.read<WeatherProvider>().selectCity(city);
    Navigator.of(context).pop();
  }

  void _useGps() {
    context.read<WeatherProvider>().loadFromGps();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(hintText: 'Rechercher une ville…'),
          onChanged: _onChanged,
          onSubmitted: (value) {
            _debounce?.cancel();
            if (value.trim().length >= 2) _search(value.trim());
          },
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: ListView(
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_query.length < 2) ..._buildDefaultContent(favorites),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(_message!, textAlign: TextAlign.center),
            ),
          for (final city in _results)
            ListTile(
              leading: const Icon(Icons.location_city),
              title: Text(city.name),
              subtitle: Text(city.subtitle),
              trailing: IconButton(
                tooltip: 'Favori',
                icon: Icon(
                  favorites.isFavorite(city) ? Icons.star : Icons.star_border,
                ),
                onPressed: () => favorites.toggle(city),
              ),
              onTap: () => _select(city),
            ),
        ],
      ),
    );
  }

  /// Contenu affiché tant que l'utilisateur n'a rien tapé.
  List<Widget> _buildDefaultContent(FavoritesProvider favorites) {
    return [
      ListTile(
        leading: const Icon(Icons.my_location),
        title: const Text('Utiliser ma position'),
        onTap: _useGps,
      ),
      const Divider(),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text('Favoris', style: Theme.of(context).textTheme.titleSmall),
      ),
      if (favorites.favorites.isEmpty)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Aucun favori pour le moment. Touchez l’étoile d’une ville pour l’ajouter.',
          ),
        ),
      for (final city in favorites.favorites)
        ListTile(
          leading: const Icon(Icons.star, color: Colors.amber),
          title: Text(city.name),
          subtitle: Text(city.subtitle),
          trailing: IconButton(
            tooltip: 'Retirer des favoris',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => favorites.remove(city),
          ),
          onTap: () => _select(city),
        ),
    ];
  }
}
