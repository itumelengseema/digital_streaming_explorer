import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:digital_streaming_explorer/core/network/interceptors/logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('LoggingInterceptor', () {
    late Dio dio;
    late List<String> logs;
    setUp(() {
      logs = [];
      dio = networkContainer().read(dioProvider);
      dio.httpClientAdapter = MemoryAdapter();
      dio.interceptors.add(LoggingInterceptor(log: logs.add));
    });

    for (final entry in const {
      'movie/popular': '/movie/popular',
      'movie/upcoming': '/movie/upcoming',
      'movie/now_playing': '/movie/now_playing',
      'movie/top_rated': '/movie/top_rated',
      'movie/private-id': '/movie/{id}',
      'search/movie': '/search/movie',
      'search/multi': '/search/multi',
      'discover/movie': '/discover/movie',
      'authentication': '/authentication',
      'configuration': '/configuration',
      'private/path': '[redacted endpoint]',
    }.entries) {
      test('logs only the safe endpoint for /${entry.key}', () async {
        await dio.get<Object?>('/${entry.key}');
        expect(logs.first, '[HTTP] GET ${entry.value}');
      });
    }

    for (final status in [200, 401, null]) {
      test('logs only method, route, outcome and timing for $status', () async {
        final adapter = MemoryAdapter(
          status: status ?? 200,
          body: '{"data":"private-response"}',
          error: status == null ? DioExceptionType.connectionError : null,
        );
        dio.httpClientAdapter = adapter;
        final request = dio.post<Object?>(
          '/search/movie?api_key=private-key',
          queryParameters: {'query': 'private-search'},
          data: {'text': 'private-body'},
        );
        if (status == 200) {
          await request;
        } else {
          await expectLater(request, throwsA(isA<DioException>()));
        }
        expect(
          adapter.requests.single.headers['Authorization'],
          'Bearer fake-test-token',
        );
        final outcome = switch (status) {
          200 => '200 POST /search/movie',
          401 => '401 POST /search/movie | badResponse',
          _ => 'NO_STATUS POST /search/movie | connectionError',
        };
        final prefix = RegExp.escape('[HTTP] $outcome | ');
        expect(logs, [
          '[HTTP] POST /search/movie',
          matches(
            RegExp(
              '^$prefix'
              r'\d+ms$',
            ),
          ),
        ]);
      });
    }

    test('reports unknown timing if request metadata was cleared', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.extra.clear();
            handler.next(options);
          },
        ),
      );
      await dio.get<Object?>('/configuration');
      expect(logs.last, '[HTTP] 200 GET /configuration | unknown');
    });
  });
}
