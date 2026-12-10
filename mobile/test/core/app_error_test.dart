import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_kasir/core/error/app_error.dart';

void main() {
  group('AppErrorMapper', () {
    test('maps Connect-RPC error codes to domain errors', () {
      final req = RequestOptions(path: '/pos.v1.SaleService/CreateSale');

      final unauth = AppErrorMapper.fromDio(
        DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 401,
            data: {'code': 'unauthenticated', 'message': 'sesi habis'},
          ),
        ),
      );
      expect(unauth, isA<AuthError>());
      expect(unauth.message, 'sesi habis');

      final perm = AppErrorMapper.fromDio(
        DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 403,
            data: {'code': 'permission_denied', 'message': 'khusus owner'},
          ),
        ),
      );
      expect(perm, isA<PermissionError>());

      final conflict = AppErrorMapper.fromDio(
        DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 412,
            data: {'code': 'failed_precondition', 'message': 'Stok tidak cukup'},
          ),
        ),
      );
      expect(conflict, isA<ConflictError>());
    });

    test('maps timeouts to NetworkError', () {
      final req = RequestOptions(path: '/healthz');
      final err = AppErrorMapper.fromDio(
        DioException(
          requestOptions: req,
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(err, isA<NetworkError>());
    });
  });
}
