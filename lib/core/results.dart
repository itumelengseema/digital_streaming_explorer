import 'package:digital_streaming_explorer/core/enums/app_error.dart';

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppError error;
}
