import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:digital_streaming_explorer/data/repositories/movie_repository.dart';
import 'package:digital_streaming_explorer/data/services/movie_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MovieRepository', () {
    test('retains its injected movie service', () {
      final service = MovieService(Dio());

      final repository = MovieRepository(service);

      expect(identical(repository.movieService, service), isTrue);
      service.dio.close();
    });

    test('provider resolves with the movie service dependency', () {
      final service = MovieService(Dio());
      addTearDown(service.dio.close);

      final overriddenContainer = ProviderContainer.test(
        overrides: [movieServiceProvider.overrideWithValue(service)],
      );
      addTearDown(overriddenContainer.dispose);
      final repository = overriddenContainer.read(movieRepositoryProvider);

      expect(repository, isA<MovieRepository>());
      expect(identical(repository.movieService, service), isTrue);
    });

    test('resolves the complete Dio to service to repository chain', () {
      final dio = Dio();
      final container = ProviderContainer.test(
        overrides: [dioProvider.overrideWithValue(dio)],
      );
      addTearDown(container.dispose);

      final repository = container.read(movieRepositoryProvider);

      expect(repository.movieService, isA<MovieService>());
      expect(identical(repository.movieService.dio, dio), isTrue);
    });

    test('uses an overridden movie service', () {
      final container = ProviderContainer.test();
      addTearDown(container.dispose);
      final service = MovieService(Dio());
      addTearDown(service.dio.close);

      final overriddenContainer = ProviderContainer.test(
        overrides: [movieServiceProvider.overrideWithValue(service)],
      );
      addTearDown(overriddenContainer.dispose);
      final repository = overriddenContainer.read(movieRepositoryProvider);

      expect(identical(repository, service), isFalse);
      expect(identical(repository.movieService, service), isTrue);
    });
  });
}
