import 'package:digital_streaming_explorer/app/config/tmdb_config_provider.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:digital_streaming_explorer/core/network/interceptors/logging_interceptor.dart';
import 'package:digital_streaming_explorer/core/network/interceptors/tmdb_auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config_provider.dart';

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(tmdbConfigProvider);
  final environment = ref.watch(appConfigProvider).environment;

  config.validate();
  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      responseType: ResponseType.json,
      followRedirects: false,
      headers: const {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(TmdbAuthInterceptor(config));

  if (kDebugMode &&
      config.enableLogging &&
      environment != AppEnvironment.production) {
    dio.interceptors.add(LoggingInterceptor(log: debugPrint));
  }

  ref.onDispose(() {
    dio.close();
  });

  return dio;
});
