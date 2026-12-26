import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:digital_streaming_explorer/core/network/dio_error_mapper.dart';
import 'package:digital_streaming_explorer/core/results.dart';
import 'package:dio/dio.dart';

/// Executes an API request and maps failures into typed results.
///
/// The decoder must throw a [FormatException] when required fields
/// are missing or contain unexpected data types.
Future<Result<T>> executeRequest<T>({
  required Future<Response<Object?>> Function() request,
  required T Function(Map<String, Object?> json) decode,
}) async {
  try {
    final response = await request();
    final data = response.data;

    if (data is! Map<String, Object?>) {
      return Failure<T>(AppError.invalidResponse);
    }

    return Success<T>(decode(data));
  } on DioException catch (exception) {
    return Failure<T>(DioErrorMapper.map(exception));
  } on FormatException {
    return Failure<T>(AppError.invalidResponse);
  }
}
