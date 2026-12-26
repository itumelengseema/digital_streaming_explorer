import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:digital_streaming_explorer/core/network/interceptors/logging_interceptor.dart';
import 'package:digital_streaming_explorer/core/network/interceptors/tmdb_auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('dioProvider', () {
    test('creates a Dio instance and reuses it within a container', () {
      final container = networkContainer();
      addTearDown(container.dispose);

      final first = container.read(dioProvider);
      final second = container.read(dioProvider);

      expect(first, isA<Dio>());
      expect(identical(first, second), isTrue);
    });

    test('provides independent instances from independent containers', () {
      final firstContainer = networkContainer();
      final secondContainer = networkContainer();
      addTearDown(firstContainer.dispose);
      addTearDown(secondContainer.dispose);

      final first = firstContainer.read(dioProvider);
      final second = secondContainer.read(dioProvider);

      expect(identical(first, second), isFalse);
    });

    test('can be disposed with its provider container', () {
      final container = networkContainer();
      final dio = container.read(dioProvider);
      final adapter = MemoryAdapter();
      dio.httpClientAdapter = adapter;
      expect(adapter.closed, isFalse);

      expect(() => container.dispose(), returnsNormally);
      expect(dio, isA<Dio>());
      expect(adapter.closed, isTrue);
    });

    test('validates configuration before exposing a client', () {
      final container = networkContainer(config: fakeConfig(accessToken: ''));
      expect(
        () => container.read(dioProvider),
        throwsA(
          isA<ProviderException>().having(
            (e) => e.exception,
            'cause',
            isA<StateError>(),
          ),
        ),
      );
    });

    test('uses configured timeouts and JSON without redirects or default credentials', () {
      final config = fakeConfig();
      final dio = networkContainer(config: config).read(dioProvider);
      final options = dio.options;
      expect(options.baseUrl, config.baseUrl);
      expect(options.connectTimeout, config.connectTimeout);
      expect(options.receiveTimeout, config.receiveTimeout);
      expect(options.headers['Accept'], 'application/json');
      expect(options.headers, isNot(contains('Authorization')));
      expect(options.responseType, ResponseType.json);
      expect(options.followRedirects, isFalse);
      expect(dio.interceptors.whereType<TmdbAuthInterceptor>(), hasLength(1));
    });

    for (final environment in AppEnvironment.values) {
      for (final enabled in [true, false]) {
        test(
          'debug logging in ${environment.name} with enableLogging=$enabled',
          () {
            final dio = networkContainer(
              environment: environment,
              config: fakeConfig(enableLogging: enabled),
            ).read(dioProvider);
            final loggers = dio.interceptors.whereType<LoggingInterceptor>();
            expect(
              loggers,
              hasLength(
                enabled && environment != AppEnvironment.production ? 1 : 0,
              ),
            );
          },
        );
      }
    }
  });
}
