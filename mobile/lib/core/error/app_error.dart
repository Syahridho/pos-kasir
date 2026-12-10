import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';

/// Tipe error domain aplikasi dengan pesan ramah Bahasa Indonesia.
sealed class AppError implements Exception {
  const AppError(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

final class NetworkError extends AppError {
  const NetworkError(super.message, {super.code});
}

final class AuthError extends AppError {
  const AuthError(super.message, {super.code});
}

final class PermissionError extends AppError {
  const PermissionError(super.message, {super.code});
}

final class ValidationError extends AppError {
  const ValidationError(super.message, {super.code});
}

final class ConflictError extends AppError {
  const ConflictError(super.message, {super.code});
}

final class ServerError extends AppError {
  const ServerError(super.message, {super.code});
}

final class UnknownError extends AppError {
  const UnknownError(super.message, {super.code});
}

/// Memetakan DioException / payload error Connect-RPC menjadi [AppError].
class AppErrorMapper {
  const AppErrorMapper._();

  static AppError fromDio(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkError(AppStrings.errTimeout, code: 'timeout');
      case DioExceptionType.connectionError:
        return const NetworkError(AppStrings.errNetwork, code: 'connection');
      case DioExceptionType.cancel:
        return const NetworkError('Permintaan dibatalkan.', code: 'canceled');
      case DioExceptionType.badResponse:
        return _fromResponse(err.response);
      case DioExceptionType.badCertificate:
        return const NetworkError(
          'Sertifikat keamanan server tidak valid.',
          code: 'bad_certificate',
        );
      case DioExceptionType.unknown:
        return const NetworkError(AppStrings.errNetwork, code: 'unknown_io');
    }
  }

  static AppError _fromResponse(Response<dynamic>? res) {
    final status = res?.statusCode ?? 500;
    final body = _decodeJsonMap(res?.data);
    final connectCode = body?['code'] as String?;
    final serverMessage =
        (body?['message'] as String?) ?? (body?['error'] as String?);
    final cleanMsg =
        (serverMessage != null && serverMessage.trim().isNotEmpty)
            ? serverMessage.trim()
            : null;

    if (connectCode != null) {
      switch (connectCode) {
        case 'unauthenticated':
          return AuthError(
            cleanMsg ?? AppStrings.errUnauthenticated,
            code: connectCode,
          );
        case 'permission_denied':
          return PermissionError(
            cleanMsg ?? AppStrings.errPermission,
            code: connectCode,
          );
        case 'invalid_argument':
        case 'out_of_range':
        case 'not_found':
          return ValidationError(
            cleanMsg ?? 'Data tidak valid atau tidak ditemukan.',
            code: connectCode,
          );
        case 'failed_precondition':
        case 'already_exists':
        case 'aborted':
          return ConflictError(
            cleanMsg ?? 'Tindakan tidak dapat diproses saat ini.',
            code: connectCode,
          );
        case 'resource_exhausted':
          return ValidationError(
            cleanMsg ?? 'Terlalu banyak percobaan. Silakan tunggu sebentar.',
            code: connectCode,
          );
        case 'unavailable':
        case 'deadline_exceeded':
          return NetworkError(
            cleanMsg ?? AppStrings.errNetwork,
            code: connectCode,
          );
        default:
          return ServerError(
            cleanMsg ?? AppStrings.errServer,
            code: connectCode,
          );
      }
    }

    if (status == 401) {
      return AuthError(
        cleanMsg ?? AppStrings.errUnauthenticated,
        code: 'http_401',
      );
    }
    if (status == 403) {
      return PermissionError(
        cleanMsg ?? AppStrings.errPermission,
        code: 'http_403',
      );
    }
    if (status == 400 || status == 413 || status == 422 || status == 429) {
      return ValidationError(
        cleanMsg ?? 'Permintaan tidak valid.',
        code: 'http_$status',
      );
    }
    if (status == 409) {
      return ConflictError(
        cleanMsg ?? 'Terjadi konflik data.',
        code: 'http_409',
      );
    }
    if (status >= 500) {
      return ServerError(
        cleanMsg ?? AppStrings.errServer,
        code: 'http_$status',
      );
    }
    return UnknownError(cleanMsg ?? AppStrings.errUnknown, code: 'http_$status');
  }

  static Map<String, dynamic>? _decodeJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      try {
        final parsed = jsonDecode(data);
        if (parsed is Map<String, dynamic>) return parsed;
      } catch (_) {}
    }
    if (data is List<int> && data.isNotEmpty) {
      try {
        final parsed = jsonDecode(utf8.decode(data));
        if (parsed is Map<String, dynamic>) return parsed;
      } catch (_) {}
    }
    return null;
  }
}
