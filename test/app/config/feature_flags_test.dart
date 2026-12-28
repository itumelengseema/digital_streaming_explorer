import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeatureFlags', () {
    test('enables Watchlist in integration', () {
      final flags = FeatureFlags.forEnvironment(AppEnvironment.integration);

      expect(flags.watchlistEnabled, isTrue);
    });

    test('enables Watchlist in staging', () {
      final flags = FeatureFlags.forEnvironment(AppEnvironment.staging);

      expect(flags.watchlistEnabled, isTrue);
    });

    test('enables Watchlist in production', () {
      final flags = FeatureFlags.forEnvironment(AppEnvironment.production);

      expect(flags.watchlistEnabled, isTrue);
    });

    test('allows Watchlist to be disabled explicitly', () {
      final flags = FeatureFlags(watchlistEnabled: false);

      expect(flags.watchlistEnabled, isFalse);
    });
  });
}
