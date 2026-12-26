import 'package:digital_streaming_explorer/app/config/tmdb_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tmdbConfigProvider = Provider<TmdbConfig>((ref) {
  return TmdbConfig.fromEnvironment();
});
