import 'dart:typed_data';

import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/config/tmdb_config.dart';
import 'package:digital_streaming_explorer/app/config/tmdb_config_provider.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

TmdbConfig fakeConfig({
  String baseUrl = 'https://api.themoviedb.org/3',
  String imageBaseUrl = 'https://image.tmdb.org/t/p',
  String accessToken = 'fake-test-token',
  bool enableLogging = false,
  Duration connectTimeout = const Duration(seconds: 4),
  Duration receiveTimeout = const Duration(seconds: 9),
}) => TmdbConfig(
  baseUrl: baseUrl,
  imageBaseUrl: imageBaseUrl,
  accessToken: accessToken,
  enableLogging: enableLogging,
  connectTimeout: connectTimeout,
  receiveTimeout: receiveTimeout,
);

ProviderContainer networkContainer({
  AppEnvironment environment = AppEnvironment.integration,
  TmdbConfig? config,
}) => ProviderContainer.test(
  overrides: [
    appConfigProvider.overrideWithValue(AppConfig(environment: environment)),
    tmdbConfigProvider.overrideWithValue(config ?? fakeConfig()),
  ],
);

class MemoryAdapter implements HttpClientAdapter {
  MemoryAdapter({
    this.body = '{}',
    this.status = 200,
    this.location,
    this.error,
  });
  final String body;
  final int status;
  final String? location;
  final DioExceptionType? error;
  final requests = <RequestOptions>[];
  bool closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (error case final type?) {
      throw DioException(
        requestOptions: options,
        type: type,
        message: 'private-error',
      );
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        if (location case final url?) 'location': [url],
      },
    );
  }

  @override
  void close({bool force = false}) {
    closed = true;
  }
}
