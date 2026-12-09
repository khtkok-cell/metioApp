import 'package:material_ui/material_ui.dart';

import '../core/errors/app_exceptions.dart';

/// Écran d'erreur : message adapté + actions possibles.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onSearch,
    this.onOpenSettings,
  });

  final AppException error;
  final VoidCallback onRetry;
  final VoidCallback onSearch;
  final VoidCallback? onOpenSettings;

  IconData get _icon => switch (error) {
    NoConnectionException() => Icons.wifi_off_rounded,
    TimeoutAppException() => Icons.timer_off_rounded,
    CityNotFoundException() => Icons.search_off_rounded,
    LocationServiceDisabledException() ||
    LocationPermissionDeniedException() => Icons.location_off_rounded,
    _ => Icons.cloud_off_rounded,
  };

  bool get _needsSettings =>
      error is LocationServiceDisabledException ||
      (error is LocationPermissionDeniedException &&
          (error as LocationPermissionDeniedException).permanent);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 80, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 17),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onSearch,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
              ),
              icon: const Icon(Icons.search),
              label: const Text('Rechercher une ville'),
            ),
            if (_needsSettings && onOpenSettings != null)
              TextButton(
                onPressed: onOpenSettings,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Ouvrir les paramètres'),
              ),
          ],
        ),
      ),
    );
  }
}
