import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/theme/app_theme.dart';
import 'package:pos_kasir/shared/shared.dart';

void main() {
  testWidgets(
    'AppDropdown displays label, stores ID, and falls back when ID is invalid',
    (tester) async {
      String selected = 'deleted-uuid';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AppDropdown<String>(
              label: 'Kategori',
              value: selected,
              fallbackValue: 'all',
              options: const [
                AppDropdownOption(value: 'all', label: 'Semua kategori'),
                AppDropdownOption(value: 'cat-1', label: 'Makanan'),
              ],
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      );

      expect(find.text('Semua kategori'), findsOneWidget);
      expect(find.text('deleted-uuid'), findsNothing);
    },
  );

  testWidgets('MoneyField formats integer Rupiah without autocomplete', (
    tester,
  ) async {
    int amount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => MoneyField(
              label: 'Uang diterima',
              value: amount,
              onChanged: (v) => setState(() => amount = v),
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '25000');
    await tester.pump();

    expect(amount, 25000);
    expect(find.text('25.000'), findsOneWidget);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enableSuggestions, isFalse);
    expect(field.autocorrect, isFalse);
  });
}
