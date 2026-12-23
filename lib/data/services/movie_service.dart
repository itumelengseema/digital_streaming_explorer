import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final movieServiceProvider = Provider<MovieService>((ref) {
  final dio = ref.watch(dioProvider);

  return MovieService(dio);
});

class MovieService {
  const MovieService(this.dio);

  final Dio dio;
}
