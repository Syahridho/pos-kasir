import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

enum AppToastType { info, success, warning, error }

class AppToast {
  const AppToast._();

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final c = context.appColors;
    final (bg, fg) = switch (type) {
      AppToastType.info => (c.infoSoft, c.infoSoftForeground),
      AppToastType.success => (c.successSoft, c.successSoftForeground),
      AppToastType.warning => (c.warningSoft, c.warningSoftForeground),
      AppToastType.error => (c.dangerSoft, c.dangerSoftForeground),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: c.border, width: 1.5),
          ),
          content: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w500,
            ),
          ),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: fg,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
