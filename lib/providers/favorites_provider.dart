import 'package:flutter/foundation.dart';

import '../data/models/city.dart';
import '../data/services/storage_service.dart';

/// Liste des villes favorites (persistée localement).
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._storage) : _favorites = _storage.readFavorites();

  final StorageService _storage;
  final List<City> _favorites;

  /// Vue en lecture seule : l'extérieur ne peut pas modifier la liste.
  List<City> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(City city) => _favorites.contains(city);

  Future<void> toggle(City city) async {
    if (isFavorite(city)) {
      _favorites.remove(city);
    } else {
      _favorites.add(city);
    }
    notifyListeners();
    await _storage.saveFavorites(_favorites);
  }

  Future<void> remove(City city) async {
    _favorites.remove(city);
    notifyListeners();
    await _storage.saveFavorites(_favorites);
  }
}
