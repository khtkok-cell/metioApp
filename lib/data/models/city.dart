/// Une ville identifiée par son nom et ses coordonnées GPS.
class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country = '',
    this.region = '',
  });

  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String region;

  /// Identifiant stable (coordonnées arrondies) : sert de clé de cache.
  String get id =>
      '${latitude.toStringAsFixed(2)}_${longitude.toStringAsFixed(2)}';

  /// "Casablanca-Settat, Maroc" : texte secondaire affiché sous le nom.
  String get subtitle =>
      [region, country].where((part) => part.isNotEmpty).join(', ');

  /// Construit une ville à partir d'un résultat de l'API de géocodage.
  factory City.fromGeocodingJson(Map<String, dynamic> json) => City(
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    country: (json['country'] as String?) ?? '',
    region: (json['admin1'] as String?) ?? '',
  );

  /// Lecture / écriture locale (favoris, dernière ville).
  factory City.fromJson(Map<String, dynamic> json) => City(
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    country: (json['country'] as String?) ?? '',
    region: (json['region'] as String?) ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'country': country,
    'region': region,
  };

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
