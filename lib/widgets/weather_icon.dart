import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/utils/weather_codes.dart';

/// Icône météo statique (utilisée dans les listes).
class WeatherIcon extends StatelessWidget {
  const WeatherIcon({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 28,
  });

  final int code;
  final bool isDay;
  final double size;

  @override
  Widget build(BuildContext context) {
    final type = WeatherType.fromCode(code);
    return Icon(
      type.icon(isDay: isDay),
      size: size,
      color: type.iconColor(isDay: isDay),
    );
  }
}

/// Icône météo animée : le soleil tourne lentement, les autres flottent.
class AnimatedWeatherIcon extends StatefulWidget {
  const AnimatedWeatherIcon({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 112,
  });

  final int code;
  final bool isDay;
  final double size;

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose(); // toujours libérer un contrôleur d'animation
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = WeatherType.fromCode(widget.code);
    final spins = type == WeatherType.clear && widget.isDay;

    return AnimatedBuilder(
      animation: _controller,
      // L'icône est construite une fois ; seule la transformation change.
      child: WeatherIcon(
        code: widget.code,
        isDay: widget.isDay,
        size: widget.size,
      ),
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi;
        if (spins) return Transform.rotate(angle: t, child: child);
        return Transform.translate(
          offset: Offset(0, math.sin(t) * 6),
          child: child,
        );
      },
    );
  }
}
