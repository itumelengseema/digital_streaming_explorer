import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {
  LoggingInterceptor({required this.log});

  final void Function(String message) log;

  static const String _timerKey = 'epicstream.requestTimer';
  String _endpoint(RequestOptions options) {
    return switch (options.uri.pathSegments) {
      ['3', 'movie', 'popular'] => '/movie/popular',
      ['3', 'movie', 'upcoming'] => '/movie/upcoming',
      ['3', 'movie', 'now_playing'] => '/movie/now_playing',
      ['3', 'movie', 'top_rated'] => '/movie/top_rated',
      ['3', 'movie', _] => '/movie/{id}',
      ['3', 'search', 'movie'] => '/search/movie',
      ['3', 'search', 'multi'] => '/search/multi',
      ['3', 'discover', 'movie'] => '/discover/movie',
      ['3', 'authentication'] => '/authentication',
      ['3', 'configuration'] => '/configuration',
      _ => '[redacted endpoint]',
    };
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_timerKey] = Stopwatch()..start();

    log('[HTTP] ${options.method} ${_endpoint(options)}');

    handler.next(options);
  }

  String _duration(RequestOptions options) {
    final timer = options.extra.remove(_timerKey);

    if (timer is! Stopwatch) {
      return 'unknown';
    }

    timer.stop();

    return '${timer.elapsedMilliseconds}ms';
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;

    log(
      '[HTTP] ${response.statusCode} '
      '${options.method} ${_endpoint(options)} '
      '| ${_duration(options)}',
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final statusCode = err.response?.statusCode;

    log(
      '[HTTP] ${statusCode ?? 'NO_STATUS'} '
      '${options.method} ${_endpoint(options)} '
      '| ${err.type.name} '
      '| ${_duration(options)}',
    );

    handler.next(err);
  }
}
