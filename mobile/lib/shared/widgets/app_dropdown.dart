import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

class AppDropdownOption<T> {
  const AppDropdownOption({required this.value, required this.label});
  final T value;
  final String label;
}

/// Dropdown yang selalu menampilkan [label], menyimpan [value], dan otomatis
/// fallback ke [fallbackValue] bila nilai saat ini tidak ada di daftar opsi.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.fallbackValue,
    this.label,
    this.hintText,
    this.enabled = true,
  });

  final List<AppDropdownOption<T>> options;
  final T value;
  final T? fallbackValue;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? hintText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasMatch = options.any((o) => o.value == value);
    final effectiveValue = hasMatch
        ? value
        : (fallbackValue ?? (options.isNotEmpty ? options.first.value : value));

    final field = DropdownButtonFormField<T>(
      initialValue: options.any((o) => o.value == effectiveValue)
          ? effectiveValue
          : null,
      isExpanded: true,
      icon: Icon(Icons.keyboard_arrow_down, color: c.mutedForeground),
      dropdownColor: c.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      decoration: InputDecoration(
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.sm,
        ),
      ),
      items: options
          .map(
            (opt) => DropdownMenuItem<T>(
              value: opt.value,
              child: Text(
                opt.label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
          .toList(),
      selectedItemBuilder: (ctx) => options
          .map(
            (opt) => Align(
              alignment: Alignment.centerLeft,
              child: Text(
                opt.label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
            ),
          )
          .toList(),
      onChanged: enabled
          ? (next) {
              if (next != null) onChanged(next);
            }
          : null,
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        field,
      ],
    );
  }
}
