import 'package:digital_streaming_explorer/app/config/tmdb_config.dart';
import 'package:dio/dio.dart';

class TmdbAuthInterceptor extends Interceptor {
  final TmdbConfig _config;
  final Uri _apiUri;

  TmdbAuthInterceptor(this._config) : _apiUri = Uri.parse(_config.baseUrl);

  bool _isTrustedDestination(Uri uri) {
    return uri.scheme == 'https' &&
        uri.host == _apiUri.host &&
        uri.port == _apiUri.port &&
        uri.userInfo.isEmpty;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_isTrustedDestination(options.uri)) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: StateError('Untrusted TMDB request destination.'),
        ),
      );
      return;
    }

    options.followRedirects = false;

    options.headers['Authorization'] = 'Bearer ${_config.accessToken}';

    handler.next(options);
  }
}
