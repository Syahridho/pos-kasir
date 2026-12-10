import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pos_kasir/core/network/connect_client.dart';
import 'package:pos_kasir/core/network/connection_provider.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/main.dart';

void main() {
  testWidgets('PosKasirApp renders foundation shell', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectionStatusProvider.overrideWith(
            (_) => ConnectionStatusNotifier(
              ConnectClient(Dio()),
              Connectivity(),
              autoStart: false,
            ),
          ),
        ],
        child: const PosKasirApp(),
      ),
    );
    await tester.pump();

    expect(find.text('POS Kasir'), findsAtLeastNWidgets(1));
    expect(find.text('Fondasi Fase 1 Siap'), findsOneWidget);
  });
}
