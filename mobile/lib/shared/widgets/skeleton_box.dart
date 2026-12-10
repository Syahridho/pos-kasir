import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

/// Placeholder loading ringan tanpa animasi berat.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
