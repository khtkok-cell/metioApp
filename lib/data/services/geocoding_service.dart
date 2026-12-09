import '../../core/config/env.dart';
import '../models/city.dart';
import 'api_client.dart';

/// Recherche de villes par nom (autocomplétion) via l'API de géocodage.
class GeocodingService {
  GeocodingService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<City>> searchCities(String query) async {
    final text = query.trim();
    if (text.length < 2) return const [];

    final uri = Uri.parse(Env.geocodingBaseUrl).replace(
      path: '/v1/search',
      queryParameters: {
        'name': text,
        'count': '8',
        'language': 'fr',
        'format': 'json',
      },
    );

    final json = await _api.getJson(uri);
    // Quand rien n'est trouvé, la clé "results" est simplement absente.
    final results = json['results'] as List<dynamic>?;
    if (results == null) return const [];

    return results
        .map((item) => City.fromGeocodingJson(item as Map<String, dynamic>))
        .toList();
  }
}
