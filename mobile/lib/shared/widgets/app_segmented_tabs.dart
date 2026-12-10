import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

class AppTabOption<T> {
  const AppTabOption({required this.value, required this.label});
  final T value;
  final String label;
}

/// Tab bersegmen bergaya pill mengikuti `Tabs` di web.
class AppSegmentedTabs<T> extends StatelessWidget {
  const AppSegmentedTabs({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<AppTabOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final active = opt.value == value;
          return Expanded(
            child: Semantics(
              button: true,
              selected: active,
              label: opt.label,
              child: InkWell(
                onTap: () => onChanged(opt.value),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: active ? c.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: active
                        ? Border.all(color: c.border, width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      opt.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? c.foreground : c.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
