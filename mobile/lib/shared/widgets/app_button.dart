import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger }

enum AppButtonSize { sm, md, lg }

/// Tombol bergaya chunky (border-2 + border-b-4 + efek tekan) mengikuti web.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.isLoading = false,
    this.leftIcon,
    this.rightIcon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final IconData? leftIcon;
  final IconData? rightIcon;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final enabled = widget.onPressed != null && !widget.isLoading;
    final isGhost = widget.variant == AppButtonVariant.ghost;

    final (bg, fg, borderCol, bottomBorderCol) = switch (widget.variant) {
      AppButtonVariant.primary => (
        c.primary,
        c.primaryForeground,
        c.primaryActive,
        c.primaryActive,
      ),
      AppButtonVariant.secondary => (
        c.secondary,
        c.secondaryForeground,
        c.border,
        c.border,
      ),
      AppButtonVariant.outline => (
        c.surface,
        c.foreground,
        c.border,
        c.border,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        c.foreground,
        Colors.transparent,
        Colors.transparent,
      ),
      AppButtonVariant.danger => (
        c.danger,
        c.dangerForeground,
        const Color(0xFF991B1B),
        const Color(0xFF991B1B),
      ),
    };

    final minHeight = switch (widget.size) {
      AppButtonSize.sm => 40.0,
      AppButtonSize.md => 48.0,
      AppButtonSize.lg => 52.0,
    };

    final hPad = switch (widget.size) {
      AppButtonSize.sm => AppSpacing.md,
      AppButtonSize.md => AppSpacing.base,
      AppButtonSize.lg => AppSpacing.lg,
    };

    final effectiveBottomWidth = isGhost ? 0.0 : (_pressed && enabled ? 2.0 : 4.0);
    final translateY = (!isGhost && _pressed && enabled) ? 2.0 : 0.0;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            transform: Matrix4.translationValues(0, translateY, 0),
            constraints: BoxConstraints(minHeight: minHeight),
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: hPad,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: isGhost
                  ? null
                  : Border(
                      top: BorderSide(color: borderCol, width: 2),
                      left: BorderSide(color: borderCol, width: 2),
                      right: BorderSide(color: borderCol, width: 2),
                      bottom: BorderSide(
                        color: bottomBorderCol,
                        width: effectiveBottomWidth,
                      ),
                    ),
            ),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ] else if (widget.leftIcon != null) ...[
                  Icon(widget.leftIcon, size: 18, color: fg),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.rightIcon != null && !widget.isLoading) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(widget.rightIcon, size: 18, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
