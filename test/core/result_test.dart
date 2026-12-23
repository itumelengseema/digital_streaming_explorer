import 'package:digital_streaming_explorer/core/enums/app_error.dart';
import 'package:digital_streaming_explorer/core/results.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Results', () {
    test('Success retains data for different generic types', () {
      const numberResult = Success<int>(42);
      const textResult = Success<String>('available');

      expect(numberResult.data, 42);
      expect(textResult.data, 'available');
    });

    test('Failure retains its supplied application error', () {
      const result = Failure<String>(AppError.timeout);

      expect(result.error, AppError.timeout);
    });

    test('supports success and failure pattern matching', () {
      const Results<int> success = Success(7);
      const Results<int> failure = Failure(AppError.notFound);

      final successMessage = switch (success) {
        Success<int>(data: final data) => 'value:$data',
        Failure<int>(error: final error) => 'error:$error',
      };
      final failureMessage = switch (failure) {
        Success<int>(data: final data) => 'value:$data',
        Failure<int>(error: final error) => 'error:$error',
      };

      expect(successMessage, 'value:7');
      expect(failureMessage, 'error:AppError.notFound');
    });
  });
}
