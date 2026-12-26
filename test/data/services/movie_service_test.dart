import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:digital_streaming_explorer/data/services/movie_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('MovieService', () {
    test('retains its injected Dio client', () {
      final dio = Dio();

      final service = MovieService(dio);

      expect(identical(service.dio, dio), isTrue);
      dio.close();
    });

    test('provider resolves with the Dio provider dependency', () {
      final container = networkContainer();
      addTearDown(container.dispose);

      final service = container.read(movieServiceProvider);

      expect(service, isA<MovieService>());
      expect(service.dio, isA<Dio>());
      expect(service.dio, same(container.read(dioProvider)));
    });

    test('uses an overridden Dio instance', () {
      final container = ProviderContainer.test(
        overrides: [dioProvider.overrideWithValue(Dio())],
      );
      addTearDown(container.dispose);

      final dio = container.read(dioProvider);
      final service = container.read(movieServiceProvider);

      expect(identical(service.dio, dio), isTrue);
    });
  });
}
