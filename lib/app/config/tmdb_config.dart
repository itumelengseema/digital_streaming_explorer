class TmdbConfig {
  final String baseUrl;
  final String imageBaseUrl;
  final String accessToken;
  final bool enableLogging;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  TmdbConfig({
    required this.baseUrl,
    required this.imageBaseUrl,
    required this.accessToken,
    required this.enableLogging,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  factory TmdbConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment('TMDB_BASE_URL');

    const imageBaseUrl = String.fromEnvironment('TMDB_IMAGE_BASE_URL');

    const accessToken = String.fromEnvironment('TMDB_ACCESS_TOKEN');

    const enableLogging = bool.fromEnvironment(
      'ENABLE_LOGGING',
      defaultValue: false,
    );

    const connectTimeoutMs = int.fromEnvironment(
      'CONNECT_TIMEOUT_MS',
      defaultValue: 15000,
    );

    const receiveTimeout = int.fromEnvironment(
      'RECEIVE_TIMEOUT_MS',
      defaultValue: 30000,
    );

    return TmdbConfig(
      baseUrl: baseUrl,
      imageBaseUrl: imageBaseUrl,
      accessToken: accessToken,
      enableLogging: enableLogging,
      connectTimeout: const Duration(milliseconds: connectTimeoutMs),
      receiveTimeout: const Duration(milliseconds: receiveTimeout),
    );
  }

  void validate() {
    final apiUri = Uri.tryParse(baseUrl);
    final imageUri = Uri.tryParse(imageBaseUrl);

    if (apiUri == null ||
        apiUri.scheme != 'https' ||
        apiUri.host != 'api.themoviedb.org' ||
        apiUri.port != 443 ||
        apiUri.userInfo.isNotEmpty ||
        apiUri.hasQuery ||
        apiUri.hasFragment) {
      throw StateError('Invalid TMDB_BASE_URL configuration.');
    }

    if (imageUri == null ||
        imageUri.scheme != 'https' ||
        imageUri.host != 'image.tmdb.org' ||
        imageUri.port != 443 ||
        imageUri.userInfo.isNotEmpty ||
        imageUri.hasQuery ||
        imageUri.hasFragment) {
      throw StateError('Invalid TMDB_IMAGE_BASE_URL configuration.');
    }

    if (accessToken.trim().isEmpty) {
      throw StateError('TMDB_ACCESS_TOKEN is missing.');
    }

    if (connectTimeout <= Duration.zero) {
      throw StateError('CONNECT_TIMEOUT_MS must be greater than zero.');
    }

    if (receiveTimeout <= Duration.zero) {
      throw StateError('RECEIVE_TIMEOUT_MS must be greater than zero.');
    }
  }
}
