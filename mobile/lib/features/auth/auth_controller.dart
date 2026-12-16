import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/network/connect_client.dart';
import 'package:pos_kasir/core/storage/secure_storage.dart';

enum AuthStatus { loading, unauthenticated, authenticated }

class AuthEmployee {
  const AuthEmployee({
    required this.id,
    required this.storeId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.avatarUrl,
    required this.hasPassword,
  });

  final String id;
  final int storeId;
  final String name;
  final String email;
  final String role;
  final String status;
  final String avatarUrl;
  final bool hasPassword;

  bool get isOwner => role == 'owner';

  factory AuthEmployee.fromJson(Map<String, dynamic> json) {
    return AuthEmployee(
      id: (json['id'] as String?) ?? '',
      storeId: (json['storeId'] as num?)?.toInt() ?? 1,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'cashier',
      status: (json['status'] as String?) ?? 'active',
      avatarUrl: (json['avatarUrl'] as String?) ?? '',
      hasPassword: (json['hasPassword'] as bool?) ?? false,
    );
  }
}

class AuthState {
  const AuthState({
    required this.status,
    this.employee,
    this.error,
    this.busy = false,
    this.registrationOpen = false,
  });

  final AuthStatus status;
  final AuthEmployee? employee;
  final String? error;
  final bool busy;
  final bool registrationOpen;

  AuthState copyWith({
    AuthStatus? status,
    AuthEmployee? employee,
    bool clearEmployee = false,
    String? error,
    bool clearError = false,
    bool? busy,
    bool? registrationOpen,
  }) {
    return AuthState(
      status: status ?? this.status,
      employee: clearEmployee ? null : (employee ?? this.employee),
      error: clearError ? null : (error ?? this.error),
      busy: busy ?? this.busy,
      registrationOpen: registrationOpen ?? this.registrationOpen,
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final client = ref.watch(connectClientProvider);
    final storage = ref.watch(sessionStorageProvider);
    return AuthController(client, storage);
  },
);

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._client, this._storage)
    : super(const AuthState(status: AuthStatus.loading)) {
    restoreSession();
  }

  final ConnectClient _client;
  final SessionTokenStorage _storage;

  Future<void> restoreSession() async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    var regOpen = false;
    try {
      final regRes = await _client.getWithRetry<Map<String, dynamic>>(
        '/auth/registration-status',
        maxAttempts: 1,
      );
      regOpen = (regRes.data?['open'] as bool?) ?? false;
    } catch (_) {
      // Abaikan bila offline / belum terjangkau.
    }

    try {
      final res = await _client.getWithRetry<Map<String, dynamic>>(
        '/auth/me',
        maxAttempts: 1,
      );
      final data = res.data;
      if (data != null && (data['id'] as String?)?.isNotEmpty == true) {
        state = AuthState(
          status: AuthStatus.authenticated,
          employee: AuthEmployee.fromJson(data),
          registrationOpen: regOpen,
        );
        return;
      }
    } catch (_) {
      // Belum login / sesi berakhir.
    }

    state = AuthState(
      status: AuthStatus.unauthenticated,
      registrationOpen: regOpen,
    );
  }

  Future<void> loginWithPassword(String email, String password) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final res = await _client.postJson(
        '/auth/login',
        body: {'email': email.trim(), 'password': password},
      );
      final data = res.data;
      if (data is Map<String, dynamic> &&
          (data['id'] as String?)?.isNotEmpty == true) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          employee: AuthEmployee.fromJson(data),
          busy: false,
          clearError: true,
        );
        return;
      }
      state = state.copyWith(
        busy: false,
        error: 'Respons server tidak valid.',
      );
    } on AppError catch (e) {
      state = state.copyWith(busy: false, error: e.message);
    } catch (_) {
      state = state.copyWith(
        busy: false,
        error: 'Gagal masuk. Periksa koneksi internet dan coba lagi.',
      );
    }
  }

  Future<String> registerWithEmail(String email) async {
    final res = await _client.postJson(
      '/auth/register-email',
      body: {'email': email.trim()},
    );
    final data = res.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'Cek email Anda untuk melanjutkan.';
  }

  Future<void> logout() async {
    state = state.copyWith(busy: true);
    try {
      await _client.postJson('/auth/logout');
    } catch (_) {
      // Tetap keluar di sisi klien.
    } finally {
      if (!kIsWeb) {
        await _storage.clearToken();
      }
      state = AuthState(
        status: AuthStatus.unauthenticated,
        registrationOpen: state.registrationOpen,
      );
    }
  }
}
