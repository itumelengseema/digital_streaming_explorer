import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:dio/dio.dart';

abstract final class DioErrorMapper {
  static AppError map(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => AppError.timeout,

      DioExceptionType.connectionError => AppError.network,

      DioExceptionType.badResponse => _mapStatusCode(
        exception.response?.statusCode,
      ),

      DioExceptionType.unknown when exception.error is FormatException =>
        AppError.invalidResponse,

      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => AppError.unknown,
    };
  }

  static AppError _mapStatusCode(int? statusCode) {
    if (statusCode == null) {
      return AppError.unknown;
    }

    return switch (statusCode) {
      401 => AppError.unauthorized,
      403 => AppError.forbidden,
      404 => AppError.notFound,
      408 => AppError.timeout,
      >= 500 && < 600 => AppError.server,
      _ => AppError.unknown,
    };
  }
}
