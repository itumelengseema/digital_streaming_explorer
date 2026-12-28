import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:digital_streaming_explorer/app/config/route_availability.dart';
import 'package:digital_streaming_explorer/core/enums/app_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RouteAvailability', () {
    for (final enabled in [true, false]) {
      final flags = FeatureFlags(watchlistEnabled: enabled);
      final state = enabled ? 'enabled' : 'disabled';

      for (final route in [AppRoute.home, AppRoute.search, AppRoute.account]) {
        test('${route.name} remains available when Watchlist is $state', () {
          expect(route.isAvailable(flags), isTrue);
        });
      }

      test('Watchlist availability matches the $state flag', () {
        expect(AppRoute.watchlist.isAvailable(flags), enabled);
      });
    }
  });
}
