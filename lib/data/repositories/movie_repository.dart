import 'package:digital_streaming_explorer/data/services/movie_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final movieService = ref.watch(movieServiceProvider);

  return MovieRepository(movieService);
});

class MovieRepository {
  const MovieRepository(this.movieService);

  final MovieService movieService;
}
