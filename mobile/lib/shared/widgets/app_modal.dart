import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

/// Modal / Dialog responsif dengan radius xl (20), padding 24dp, tombol tutup kotak membulat,
/// dan progress bar bersegmen opsional untuk alur multi-langkah.
class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.footer,
    this.currentStep,
    this.totalSteps,
    this.maxWidth = 520,
    this.onClose,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
  final int? currentStep;
  final int? totalSteps;
  final double maxWidth;
  final VoidCallback? onClose;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (AppBreakpoints.isCompact(width)) {
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        isDismissible: barrierDismissible,
        enableDrag: barrierDismissible,
        backgroundColor: Colors.transparent,
        builder: (ctx) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: builder(ctx),
        ),
      );
    }
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = AppBreakpoints.isCompact(width);

    final content = Container(
      constraints: BoxConstraints(
        maxWidth: isCompact ? double.infinity : maxWidth,
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: isCompact
            ? const BorderRadius.vertical(top: Radius.circular(AppRadius.xl))
            : BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: c.border, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (currentStep != null && totalSteps != null && totalSteps! > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.base,
                AppSpacing.xl,
                0,
              ),
              child: Row(
                children: List.generate(totalSteps!, (idx) {
                  final active = idx < currentStep!;
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(
                        right: idx == totalSteps! - 1 ? 0 : AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: active ? c.primary : c.secondary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  );
                }),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.base,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleLarge),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Semantics(
                  button: true,
                  label: AppStrings.close,
                  child: InkWell(
                    onTap: onClose ?? () => Navigator.of(context).maybePop(),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.secondary,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: c.border, width: 1.5),
                      ),
                      child: Icon(Icons.close, size: 18, color: c.foreground),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: body,
            ),
          ),
          if (footer != null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.border, width: 1.5)),
              ),
              child: footer,
            )
          else
            const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );

    if (isCompact) return SafeArea(top: false, child: content);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.base),
      child: content,
    );
  }
}
