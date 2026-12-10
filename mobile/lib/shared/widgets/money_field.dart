import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/utils/formatters.dart';

/// Input nominal uang Rupiah (integer penuh, format ribuan titik, tanpa autocomplete).
class MoneyField extends StatefulWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hintText = '0',
    this.errorText,
    this.helperText,
    this.enabled = true,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final String hintText;
  final String? errorText;
  final String? helperText;
  final bool enabled;

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatValue(widget.value));
  }

  @override
  void didUpdateWidget(covariant MoneyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentParsed = AppFormat.parseRupiahDigits(_controller.text);
    if (widget.value != currentParsed) {
      final formatted = _formatValue(widget.value);
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatValue(int val) => val <= 0 ? '' : AppFormat.thousandsId(val);

  void _handleChanged(String raw) {
    final parsed = AppFormat.parseRupiahDigits(raw);
    final formatted = _formatValue(parsed);
    if (_controller.text != formatted) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    widget.onChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          enableSuggestions: false,
          autocorrect: false,
          autofillHints: null,
          onChanged: _handleChanged,
          decoration: InputDecoration(
            hintText: widget.hintText,
            helperText: widget.helperText,
            errorText: widget.errorText,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.base,
                right: AppSpacing.sm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rp',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
          ),
        ),
      ],
    );
  }
}
