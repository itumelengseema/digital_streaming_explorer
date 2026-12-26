import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:digital_streaming_explorer/core/network/dio_error_mapper.dart';
import 'package:digital_streaming_explorer/core/results.dart';
import 'package:dio/dio.dart';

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

    final result = decode(data);

    return Success<T>(result);
  } on DioException catch (exception) {
    return Failure<T>(DioErrorMapper.map(exception));
  } on FormatException {
    return Failure<T>(AppError.invalidResponse);
  }
}
