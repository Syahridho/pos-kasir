import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:protobuf/protobuf.dart';
import 'package:pos_kasir/core/config/app_config.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/storage/secure_storage.dart';

/// Callback ketika sesi dinyatakan tidak valid (401 / unauthenticated).
final onUnauthenticatedProvider = Provider<Future<void> Function()>((ref) {
  return () async {};
});

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(sessionStorageProvider);
  final onUnauth = ref.watch(onUnauthenticatedProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      // Di Flutter Web, browser mengelola cookie HttpOnly lewat withCredentials.
      extra: kIsWeb ? const {'withCredentials': true} : const {},
    ),
  );

  dio.interceptors.add(
    _SessionCookieInterceptor(storage: storage, onUnauthenticated: onUnauth),
  );
  return dio;
});

final connectClientProvider = Provider<ConnectClient>((ref) {
  return ConnectClient(ref.watch(dioProvider));
});

class _SessionCookieInterceptor extends Interceptor {
  _SessionCookieInterceptor({
    required this.storage,
    required this.onUnauthenticated,
  });

  final SessionTokenStorage storage;
  final Future<void> Function() onUnauthenticated;

  static final RegExp _cookieRegex = RegExp(r'pos_session=([^;]+)');

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!kIsWeb) {
      final token = await storage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Cookie'] = 'pos_session=$token';
      }
      // Klien native Android/iOS mengirim Origin sesuai baseUrl agar lolos cek CSRF backend.
      options.headers.putIfAbsent('Origin', () => AppConfig.baseUrl);
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    if (!kIsWeb) {
      final setCookies = response.headers['set-cookie'];
      if (setCookies != null) {
        for (final raw in setCookies) {
          final match = _cookieRegex.firstMatch(raw);
          if (match != null) {
            final value = match.group(1) ?? '';
            if (value.isNotEmpty) {
              await storage.writeToken(value);
            }
          }
        }
      }
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final mapped = AppErrorMapper.fromDio(err);
    final path = err.requestOptions.path;
    final isAuthEndpoint =
        path.startsWith('/auth/google') ||
        path.startsWith('/auth/login') ||
        path.startsWith('/auth/me') ||
        path.startsWith('/auth/register');
    if (mapped is AuthError && !isAuthEndpoint) {
      if (!kIsWeb) {
        await storage.clearToken();
      }
      await onUnauthenticated();
    }
    handler.next(err);
  }
}

/// Klien Connect-RPC (`application/proto`) dan HTTP di atas [Dio].
class ConnectClient {
  ConnectClient(this._dio);

  final Dio _dio;

  /// Memanggil RPC unary Connect memakai biner Protobuf.
  Future<Res> callUnary<Req extends GeneratedMessage, Res extends GeneratedMessage>(
    String procedure,
    Req request,
    Res responseInstance, {
    CancelToken? cancelToken,
  }) async {
    try {
      final res = await _dio.post<List<int>>(
        procedure,
        data: request.writeToBuffer(),
        cancelToken: cancelToken,
        options: Options(
          contentType: 'application/proto',
          responseType: ResponseType.bytes,
          headers: const {'Connect-Protocol-Version': '1'},
        ),
      );
      final bytes = res.data;
      if (bytes != null && bytes.isNotEmpty) {
        responseInstance.mergeFromBuffer(Uint8List.fromList(bytes));
      }
      return responseInstance;
    } on DioException catch (e) {
      throw AppErrorMapper.fromDio(e);
    }
  }

  /// GET dengan retry & backoff eksponensial untuk endpoint idempoten (mis. `/healthz`).
  Future<Response<T>> getWithRetry<T>(
    String path, {
    int maxAttempts = 2,
    Duration initialDelay = const Duration(milliseconds: 300),
    CancelToken? cancelToken,
  }) async {
    var attempt = 0;
    var delay = initialDelay;
    while (true) {
      attempt++;
      try {
        return await _dio.get<T>(path, cancelToken: cancelToken);
      } on DioException catch (e) {
        final mapped = AppErrorMapper.fromDio(e);
        if (attempt >= maxAttempts || mapped is! NetworkError) {
          throw mapped;
        }
        await Future<void>.delayed(delay);
        delay *= 2;
      }
    }
  }

  /// POST JSON (mis. `/auth/google`, `/auth/logout`).
  Future<Response<dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      return await _dio.post<dynamic>(
        path,
        data: body,
        options: Options(contentType: Headers.jsonContentType),
      );
    } on DioException catch (e) {
      throw AppErrorMapper.fromDio(e);
    }
  }

  /// Upload gambar multipart (`POST /upload` atau `POST /work/upload-attachment`).
  Future<String> uploadImage(
    String path, {
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    try {
      final form = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: filename,
          contentType: DioMediaType.parse(mimeType),
        ),
      });
      final res = await _dio.post<Map<String, dynamic>>(path, data: form);
      return (res.data?['image_url'] as String?) ?? '';
    } on DioException catch (e) {
      throw AppErrorMapper.fromDio(e);
    }
  }
}
