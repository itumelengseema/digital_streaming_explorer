import 'package:digital_streaming_explorer/app/config/tmdb_config_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network.dart';

void main() {
  group('TmdbConfig', () {
    test(
      'accepts trusted HTTPS URLs with implicit or explicit default ports',
      () {
        expect(fakeConfig().validate, returnsNormally);
        expect(
          fakeConfig(
            baseUrl: 'https://api.themoviedb.org:443/3',
            imageBaseUrl: 'https://image.tmdb.org:443/t/p',
          ).validate,
          returnsNormally,
        );
      },
    );

    test(
      'defaults to empty required values and logging off without defines',
      () {
        final config = ProviderContainer.test().read(tmdbConfigProvider);
        expect(config.baseUrl, isEmpty);
        expect(config.imageBaseUrl, isEmpty);
        expect(config.accessToken.isEmpty, isTrue);
        expect(config.enableLogging, isFalse);
        expect(config.validate, throwsStateError);
      },
    );
    test('defaults to 15 second connect and 30 second receive timeouts', () {
      final config = ProviderContainer.test().read(tmdbConfigProvider);
      expect(
        [config.connectTimeout, config.receiveTimeout],
        const [Duration(seconds: 15), Duration(seconds: 30)],
      );
    });
    for (final token in ['', '  \t\n']) {
      test('rejects ${token.isEmpty ? "missing" : "blank"} token', () {
        expect(fakeConfig(accessToken: token).validate, throwsStateError);
      });
    }
    for (final api in [true, false]) {
      final host = api ? 'api.themoviedb.org' : 'image.tmdb.org';
      final field = api ? 'TMDB_BASE_URL' : 'TMDB_IMAGE_BASE_URL';
      for (final url in [
        '',
        'https://[',
        '/3',
        'http://$host',
        'https://$host.example.org',
        'https://$host:444',
        'https://user@$host',
        'https://$host/path?q=x',
        'https://$host/path#part',
      ]) {
        test('rejects $field "$url"', () {
          final config = api
              ? fakeConfig(baseUrl: url)
              : fakeConfig(imageBaseUrl: url);
          expect(
            config.validate,
            throwsA(
              isA<StateError>().having(
                (e) => e.message,
                'message',
                contains(field),
              ),
            ),
          );
        });
      }
    }
    for (final timeout in const [Duration.zero, Duration(milliseconds: -1)]) {
      test('rejects connect timeout $timeout', () {
        expect(fakeConfig(connectTimeout: timeout).validate, throwsStateError);
      });
      test('rejects receive timeout $timeout', () {
        expect(fakeConfig(receiveTimeout: timeout).validate, throwsStateError);
      });
    }
  });
}
