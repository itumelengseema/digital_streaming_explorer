import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('TmdbAuthInterceptor', () {
    late Dio dio;
    late MemoryAdapter adapter;
    setUp(() {
      dio = networkContainer().read(dioProvider);
      adapter = MemoryAdapter();
      dio.httpClientAdapter = adapter;
    });
    for (final path in [
      '/movie/42',
      'https://api.themoviedb.org:443/3/movie/42',
    ]) {
      test(
        'authenticates $path and overrides unsafe request options',
        () async {
          final response = await dio.get<Object?>(
            path,
            options: Options(
              headers: {'authorization': 'stale'},
              followRedirects: true,
            ),
          );
          expect(response.statusCode, 200);
          final sent = adapter.requests.single;
          expect(sent.uri.toString(), 'https://api.themoviedb.org/3/movie/42');
          expect(
            sent.headers['Authorization'],
            'Bearer ${fakeConfig().accessToken}',
          );
          expect(sent.followRedirects, isFalse);
        },
      );
    }
    for (final url in [
      'http://api.themoviedb.org:443/3',
      'https://api.themoviedb.org:444/3',
      'https://user@api.themoviedb.org/3',
      'https://api.themoviedb.org.example.org/3',
      'https://api.themoviedb.org@example.org',
      'https://image.tmdb.org/t/p',
    ]) {
      test('blocks $url before attaching credentials or sending', () async {
        await expectLater(
          dio.get<Object?>(url),
          throwsA(
            isA<DioException>()
                .having((e) => e.error, 'cause', isA<StateError>())
                .having(
                  (e) => e.requestOptions.headers,
                  'headers',
                  isNot(contains('Authorization')),
                ),
          ),
        );
        expect(adapter.requests, isEmpty);
      });
    }
    test('does not follow an external redirect', () async {
      final redirect = MemoryAdapter(
        status: 307,
        location: 'https://example.org/',
      );
      dio.httpClientAdapter = redirect;
      await expectLater(
        dio.get<Object?>('/movie/42'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            307,
          ),
        ),
      );
      expect(redirect.requests.single.followRedirects, isFalse);
    });
  });
}
