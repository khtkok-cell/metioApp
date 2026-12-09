import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

/// Squelette animé affiché pendant le chargement.
class WeatherShimmer extends StatelessWidget {
  const WeatherShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.18),
      highlightColor: Colors.white.withValues(alpha: 0.40),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          _block(width: 120, height: 120, radius: 60, center: true),
          const SizedBox(height: 16),
          _block(width: 160, height: 72, center: true),
          const SizedBox(height: 12),
          _block(width: 200, height: 18, center: true),
          const SizedBox(height: 32),
          _block(height: 130),
          const SizedBox(height: 16),
          _block(height: 190),
          const SizedBox(height: 16),
          _block(height: 220),
        ],
      ),
    );
  }

  Widget _block({
    double? width,
    required double height,
    double radius = 24,
    bool center = false,
  }) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return center ? Center(child: box) : box;
  }
}
