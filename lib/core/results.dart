import 'package:digital_streaming_explorer/core/enums/app_error.dart';

sealed class Results<T> {
  const Results();
}

final class Success<T> extends Results<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Results<T> {
  const Failure(this.error);
  final AppError error;
}
