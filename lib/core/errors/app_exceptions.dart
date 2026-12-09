/// Famille d'erreurs métier de l'application.
/// "sealed" : le compilateur connaît toutes les sous-classes possibles.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Message lisible, directement affichable à l'utilisateur.
  final String message;

  @override
  String toString() => message;
}

class NoConnectionException extends AppException {
  const NoConnectionException()
    : super('Aucune connexion Internet. Vérifiez votre réseau.');
}

class TimeoutAppException extends AppException {
  const TimeoutAppException()
    : super('Le délai d’attente est dépassé. Réessayez.');
}

class CityNotFoundException extends AppException {
  const CityNotFoundException()
    : super('Ville introuvable. Vérifiez l’orthographe.');
}

class ServerException extends AppException {
  const ServerException([this.statusCode])
    : super('Le service météo est momentanément indisponible.');

  final int? statusCode;
}

class LocationServiceDisabledException extends AppException {
  const LocationServiceDisabledException()
    : super('Le GPS est désactivé. Activez la localisation du téléphone.');
}

class LocationPermissionDeniedException extends AppException {
  const LocationPermissionDeniedException({this.permanent = false})
    : super(
        'Permission de localisation refusée. '
        'Vous pouvez rechercher une ville manuellement.',
      );

  /// Vrai si l'utilisateur a coché « Ne plus demander » (refus définitif).
  final bool permanent;
}

class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Une erreur inattendue est survenue.',
  ]);
}
