import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

enum AppBadgeVariant { neutral, success, warning, danger, info }

/// Badge pill semantik mengikuti varian web (`neutral`, `success`, `warning`, `danger`, `info`).
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = AppBadgeVariant.neutral,
    this.icon,
  });

  final String label;
  final AppBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final (bg, fg, border) = switch (variant) {
      AppBadgeVariant.neutral => (c.secondary, c.secondaryForeground, c.border),
      AppBadgeVariant.success => (
        c.successSoft,
        c.successSoftForeground,
        c.success.withValues(alpha: 0.35),
      ),
      AppBadgeVariant.warning => (
        c.warningSoft,
        c.warningSoftForeground,
        c.warning.withValues(alpha: 0.35),
      ),
      AppBadgeVariant.danger => (
        c.dangerSoft,
        c.dangerSoftForeground,
        c.danger.withValues(alpha: 0.35),
      ),
      AppBadgeVariant.info => (
        c.infoSoft,
        c.infoSoftForeground,
        c.info.withValues(alpha: 0.35),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
