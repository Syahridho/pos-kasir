import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pos_kasir/core/network/connect_client.dart';
import 'package:pos_kasir/core/network/connection_provider.dart';
import 'package:pos_kasir/core/storage/secure_storage.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/features/auth/auth_controller.dart';
import 'package:pos_kasir/main.dart';

class _StubAuthController extends AuthController {
  _StubAuthController()
    : super(ConnectClient(Dio()), _MemoryTokenStorage()) {
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      registrationOpen: true,
    );
  }

  @override
  Future<void> restoreSession() async {}
}

class _MemoryTokenStorage implements SessionTokenStorage {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}
}

void main() {
  testWidgets('PosKasirApp renders login screen when unauthenticated', (
    tester,
  ) async {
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
          authControllerProvider.overrideWith((_) => _StubAuthController()),
        ],
        child: const PosKasirApp(),
      ),
    );
    await tester.pump();

    expect(find.text('POS Kasir'), findsAtLeastNWidgets(1));
    expect(find.text('Masuk'), findsAtLeastNWidgets(1));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
