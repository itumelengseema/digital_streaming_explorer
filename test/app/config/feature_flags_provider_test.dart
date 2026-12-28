import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:digital_streaming_explorer/app/config/feature_flags_provider.dart';
import 'package:digital_streaming_explorer/app/config/tmdb_config_provider.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:digital_streaming_explorer/core/network/dio_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('featureFlagsProvider', () {
    for (final environment in AppEnvironment.values) {
      test(
        'resolves ${environment.name} defaults without TMDB or network setup',
        () {
          final container = ProviderContainer.test(
            overrides: [
              tmdbConfigProvider.overrideWith(
                (_) => fail('Unexpected TMDB configuration read'),
              ),
              dioProvider.overrideWith(
                (_) => fail('Unexpected network client creation'),
              ),
              appConfigProvider.overrideWithValue(
                AppConfig(environment: environment),
              ),
            ],
          );

          final flags = container.read(featureFlagsProvider);

          expect(
            flags.watchlistEnabled,
            FeatureFlags.forEnvironment(environment).watchlistEnabled,
          );
        },
      );
    }

    test('disables Watchlist without app configuration or affecting other containers', () {
      final defaults = ProviderContainer.test(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(environment: AppEnvironment.production),
          ),
        ],
      );
      final container = ProviderContainer.test(
        overrides: [
          featureFlagsProvider.overrideWithValue(
            FeatureFlags(watchlistEnabled: false),
          ),
        ],
      );

      final flags = container.read(featureFlagsProvider);

      expect(flags.watchlistEnabled, isFalse);
      expect(defaults.read(featureFlagsProvider).watchlistEnabled, isTrue);
    });
  });
}
