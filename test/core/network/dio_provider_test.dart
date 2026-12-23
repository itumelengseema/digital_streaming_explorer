import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dioProvider', () {
    test('creates a Dio instance and reuses it within a container', () {
      final container = ProviderContainer.test();
      addTearDown(container.dispose);

      final first = container.read(dioProvider);
      final second = container.read(dioProvider);

      expect(first, isA<Dio>());
      expect(identical(first, second), isTrue);
    });

    test('provides independent instances from independent containers', () {
      final firstContainer = ProviderContainer.test();
      final secondContainer = ProviderContainer.test();
      addTearDown(firstContainer.dispose);
      addTearDown(secondContainer.dispose);

      final first = firstContainer.read(dioProvider);
      final second = secondContainer.read(dioProvider);

      expect(identical(first, second), isFalse);
    });

    test('can be disposed with its provider container', () {
      final container = ProviderContainer.test();
      final dio = container.read(dioProvider);

      expect(() => container.dispose(), returnsNormally);
      expect(dio, isA<Dio>());
    });
  });
}
