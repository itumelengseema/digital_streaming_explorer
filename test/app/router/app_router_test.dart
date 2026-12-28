import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:digital_streaming_explorer/app/config/feature_flags_provider.dart';
import 'package:digital_streaming_explorer/app/router/app_router.dart';
import 'package:digital_streaming_explorer/core/enums/app_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// GoRouter skips route-level redirects for unmounted contexts.
class _MountedContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GoRouter createRouter({required bool watchlistEnabled}) {
    final container = ProviderContainer.test(
      overrides: [
        featureFlagsProvider.overrideWithValue(
          FeatureFlags(watchlistEnabled: watchlistEnabled),
        ),
      ],
    );
    return container.read(appRouterProvider);
  }

  group('appRouterProvider', () {
    test('starts at Home and resolves each registered route by name', () {
      final router = createRouter(watchlistEnabled: true);
      expect(router.routeInformationProvider.value.uri.path, '/');
      for (final route in AppRoute.values) {
        expect(router.namedLocation(route.name), route.path);
      }
    });

    for (final enabled in [true, false]) {
      final state = enabled ? 'enabled' : 'disabled';
      for (final location in [
        '/',
        '/watchlist',
        '/watchlist?source=notification',
      ]) {
        final destination = enabled ? location : '/';
        test(
          'resolves $location to $destination without loops when Watchlist is $state',
          () async {
            final config = createRouter(watchlistEnabled: enabled)
                .configuration;
            final match = config.findMatch(Uri.parse(location));
            expect(match.error, isNull);

            final result = await config.redirect(
              _MountedContext(),
              match,
              redirectHistory: [],
            );

            expect(result.error, isNull);
            expect(result.uri, Uri.parse(destination));
          },
        );
      }
    }
  });
}
