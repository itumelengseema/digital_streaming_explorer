import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:digital_streaming_explorer/core/network/dio_error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioErrorMapper', () {
    final options = RequestOptions(path: '/movie');
    for (final entry in const {
      DioExceptionType.connectionError: AppError.network,
      DioExceptionType.connectionTimeout: AppError.timeout,
      DioExceptionType.sendTimeout: AppError.timeout,
      DioExceptionType.receiveTimeout: AppError.timeout,
      DioExceptionType.transformTimeout: AppError.timeout,
      DioExceptionType.badCertificate: AppError.unknown,
      DioExceptionType.cancel: AppError.unknown,
      DioExceptionType.unknown: AppError.unknown,
      DioExceptionType.badResponse: AppError.unknown,
    }.entries) {
      test('maps ${entry.key.name} without a response', () {
        final exception = DioException(
          requestOptions: options,
          type: entry.key,
          error: StateError('unexpected'),
        );
        expect(DioErrorMapper.map(exception), entry.value);
      });
    }
    test('maps a wrapped FormatException to invalidResponse', () {
      final exception = DioException(
        requestOptions: options,
        error: const FormatException(),
      );
      expect(DioErrorMapper.map(exception), AppError.invalidResponse);
    });
    for (final entry in const {
      null: AppError.unknown,
      401: AppError.unauthorized,
      403: AppError.forbidden,
      404: AppError.notFound,
      408: AppError.timeout,
      499: AppError.unknown,
      500: AppError.server,
      503: AppError.server,
      599: AppError.server,
      600: AppError.unknown,
    }.entries) {
      test('maps response with status ${entry.key}', () {
        final exception = DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<Object?>(
            requestOptions: options,
            statusCode: entry.key,
          ),
        );
        expect(DioErrorMapper.map(exception), entry.value);
      });
    }
  });
}
