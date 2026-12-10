import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';

/// Input teks standar dengan label di atas, helper, dan pesan error.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.enabled = true,
    this.prefixIcon,
    this.prefixText,
    this.autofillHints,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final bool enabled;
  final IconData? prefixIcon;
  final String? prefixText;
  final Iterable<String>? autofillHints;
  final bool enableSuggestions;
  final bool autocorrect;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          enableSuggestions: enableSuggestions,
          autocorrect: autocorrect,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            errorText: errorText,
            prefixText: prefixText,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: c.mutedForeground)
                : null,
          ),
        ),
      ],
    );
  }
}
