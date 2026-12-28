# Local feature flags

A feature flag is an on/off switch in code. EpicStream uses flags to try a feature in one environment while keeping it hidden in another. This lets developers test both behaviours without removing the feature.

For example, switch off Watchlist and its button disappears from Home. Someone might still open a saved link to `/watchlist`. The router sends them to Home instead.

## Current flags

| Feature | Property | Integration | Staging | Production |
| --- | --- | --- | --- | --- |
| Watchlist | `watchlistEnabled` | `true` | `true` | `true` |

`true` means enabled. `false` means disabled. [FeatureFlags.forEnvironment](../lib/app/config/feature_flags.dart) sets all defaults in Dart. The local JSON files do not contain feature flags.

## How a flag reaches the screen

A Riverpod **provider** supplies a value to other parts of the app. Calling `ref.watch` reads that value and tells Riverpod to update the caller if the value changes.

```mermaid
flowchart TD
    A[APP_ENV and Flutter flavour] --> B[AppConfig with AppEnvironment]
    B --> C[appConfigProvider]
    C --> D[featureFlagsProvider]
    D --> E[FeatureFlags.forEnvironment]
    E --> F[HomeScreen]
    E --> G[appRouterProvider]
    F --> H[AppRoute.watchlist.isAvailable]
    G --> H
    H -->|true| I[Show button and allow route]
    H -->|false| J[Hide button and redirect to Home]
```

1. [AppEnvironment](../lib/core/enums/app_environment.dart) lists the three possible environments. This fixed list is called an enum. At [startup](../lib/main.dart), `APP_ENV` defaults to the Flutter flavour, or integration if neither is set.
2. [AppConfig.fromEnvironment](../lib/app/config/app_config.dart) checks that the environment matches the selected flavour and stores it as an `AppEnvironment`. `main()` supplies this configuration through [appConfigProvider](../lib/app/config/app_config_provider.dart) in `ProviderScope`, the widget that shares Riverpod values with the app.
3. [featureFlagsProvider](../lib/app/config/feature_flags_provider.dart) watches `appConfigProvider`. It calls `FeatureFlags.forEnvironment` to get the switches for that environment. This needs no TMDB credentials or network connection.
4. [AppRoute](../lib/core/enums/app_route.dart) defines each destination's name and path. [RouteAvailability](../lib/app/config/route_availability.dart) is a Dart extension. It adds the method `isAvailable(flags)` to each route. For Watchlist, the method returns `flags.watchlistEnabled`.
5. [HomeScreen](../lib/features/home/views/home_screen.dart) and [appRouterProvider](../lib/app/router/app_router.dart) both watch `featureFlagsProvider`. Home includes the button only when `AppRoute.watchlist.isAvailable(flags)` is true. GoRouter checks the same rule in the Watchlist route's `redirect` callback. Returning `null` allows navigation. Returning `AppRoute.home.path` sends the user to `/`.

**Known Account discrepancy.** The extension currently returns `false` for Account even though Home shows its button and the router allows access. The availability tests expect Account to stay available in both Watchlist states. Account has no feature flag.

## Enable or disable Watchlist locally

Change only the environment you want to try. This keeps the other builds unchanged.

1. Open `lib/app/config/feature_flags.dart` and find `FeatureFlags.forEnvironment`.
2. To disable Watchlist in integration, change just the integration case. Use `true` to enable it again.

   ```dart
   AppEnvironment.integration => FeatureFlags(watchlistEnabled: false),
   ```

3. If integration is already running in debug mode, use **hot restart** (capital `R` in the Flutter terminal). Hot reload can keep the previous provider values. A hot restart runs `main()` again.
4. If you changed the flavour or `APP_ENV`, stop the app and rebuild with matching values. To start integration from the repository root, run this command.

   ```sh
   fvm flutter run --flavor integration --dart-define=APP_ENV=integration
   ```

5. Check the Watchlist button on Home. With the flag off, both `/watchlist` and `/watchlist?source=notification` should lead to `/`. Home should stay open without repeated redirects.
6. Restore the intended defaults before committing. Tests that expect Watchlist to be enabled will fail while you have temporarily disabled it.

## Test feature flags

An **override** tells Riverpod to use a value you supply for a test. A **container** holds provider values. Give each test its own `ProviderContainer.test()` so an override cannot affect another test. Riverpod disposes the container after the test.

To check the real defaults, override only the environment. This example uses the same approach as the [provider tests](../test/app/config/feature_flags_provider_test.dart).

```dart
test('enables Watchlist in staging', () {
  final container = ProviderContainer.test(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(environment: AppEnvironment.staging),
      ),
    ],
  );

  expect(container.read(featureFlagsProvider).watchlistEnabled, isTrue);
});
```

To test the disabled state without editing defaults, supply the flags directly. This bypasses the need for startup configuration in this test.

```dart
test('makes Watchlist unavailable when disabled', () {
  final container = ProviderContainer.test(
    overrides: [
      featureFlagsProvider.overrideWithValue(
        FeatureFlags(watchlistEnabled: false),
      ),
    ],
  );

  final flags = container.read(featureFlagsProvider);
  expect(AppRoute.watchlist.isAvailable(flags), isFalse);
});
```

The [routing tests](../test/app/router/app_router_test.dart) read `appRouterProvider` from the overridden container. They use GoRouter's `findMatch` and `redirect` to check the final address without building a screen. Enabled links keep their query parameters. Disabled links go to Home.

Run these commands from the repository root after [setting up Flutter](../README.md#run-the-app).

```sh
fvm flutter test test/app/config/feature_flags_test.dart test/app/config/feature_flags_provider_test.dart
fvm flutter test test/core/enums/app_route_test.dart test/app/config/route_availability_test.dart
fvm flutter test test/app/router/app_router_test.dart
```

## Add a flag (hypothetical Trailers example)

Everything in this section is hypothetical. EpicStream does not currently have Trailers. Suppose we want to try it in integration before making it available elsewhere.

1. **Define the switch and its defaults.** In `lib/app/config/feature_flags.dart`, keep the existing import and update the class. Making both values required means Dart will point out any constructor calls you missed.

   ```dart
   class FeatureFlags {
     FeatureFlags({
       required this.watchlistEnabled,
       required this.trailersEnabled,
     });

     final bool watchlistEnabled;
     final bool trailersEnabled;

     factory FeatureFlags.forEnvironment(AppEnvironment environment) {
       return switch (environment) {
         AppEnvironment.integration =>
           FeatureFlags(watchlistEnabled: true, trailersEnabled: true),
         AppEnvironment.staging =>
           FeatureFlags(watchlistEnabled: true, trailersEnabled: false),
         AppEnvironment.production =>
           FeatureFlags(watchlistEnabled: true, trailersEnabled: false),
       };
     }
   }
   ```

2. **Update existing callers.** Search for `FeatureFlags(` in `lib/` and `test/`. Add `trailersEnabled: false` to existing Watchlist test fixtures. These are the sample values used by the tests. The provider already returns the whole object, so it needs no change.
3. **Give the feature a route if it has its own screen.** Add `trailers('/trailers'),` before `account('/account');` in `lib/core/enums/app_route.dart`. Add this case inside the switch in `lib/app/config/route_availability.dart`.

   ```dart
   AppRoute.trailers => flags.trailersEnabled,
   ```

4. **Protect direct links.** Once a hypothetical `TrailersScreen` exists, import it in `lib/app/router/app_router.dart`. Add this entry to the router's `routes` list. It uses the existing `flags` variable.

   ```dart
   GoRoute(
     path: AppRoute.trailers.path,
     name: AppRoute.trailers.name,
     redirect: (context, state) =>
         AppRoute.trailers.isAvailable(flags) ? null : AppRoute.home.path,
     builder: (context, state) => const Scaffold(body: TrailersScreen()),
   ),
   ```

5. **Show the button only when available.** Add a `navTrailers` message to `lib/l10n/app_en.arb` and [regenerate the localised messages](../README.md#generating-localisation-files). In `lib/features/home/views/home_screen.dart`, use the existing `flags` and `l10n` variables in the list of children.

   ```dart
   if (AppRoute.trailers.isAvailable(flags))
     TextButton(
       onPressed: () => context.pushNamed(AppRoute.trailers.name),
       child: Text(l10n.navTrailers),
     ),
   ```

   For a component without a route, skip steps 3 and 4. Use `if (flags.trailersEnabled)` around the component.

6. **Test both states.** Add this loop inside `main()` in `test/app/config/route_availability_test.dart`. Giving Watchlist the opposite value helps catch a check against the wrong flag.

   ```dart
   for (final enabled in [true, false]) {
     test('Trailers availability follows trailersEnabled=$enabled', () {
       final flags = FeatureFlags(
         watchlistEnabled: !enabled,
         trailersEnabled: enabled,
       );
       expect(AppRoute.trailers.isAvailable(flags), enabled);
     });
   }
   ```

7. **Check the defaults and links.** Extend the flag and provider tests to expect Trailers only in integration. Add `'trailers': '/trailers'` to the expected routes in `test/core/enums/app_route_test.dart`. In the router tests, let `createRouter` accept a `trailersEnabled` parameter and pass it to `FeatureFlags`. Check that `/trailers` stays open when enabled and redirects to `/` when disabled. Run the commands above.

## Best practices

- Keep environment checks in `FeatureFlags.forEnvironment`. Set a default for every environment.
- Keep each route's availability rule in one place. Use it for both navigation buttons and redirects. Avoid hardcoding separate switches in widgets or routes.
- Test every new flag in both states, including direct links where applicable.
- When a rollout is complete, remove the obsolete flag, its checks and any tests that only covered the retired state.

## Limitations

Local flags are part of the app. To change defaults for people who already have the app, distribute an updated build. Remote configuration, which would let the app fetch settings from a server, is future work.

Users can modify a client or call a server directly. A hidden button cannot secure data. The backend must still verify who the user is (authentication) and what they may do (authorisation) on protected requests.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| The feature is still visible | Check that the edited environment matches the running flavour and `APP_ENV`. Hot restart. Check that the widget reads the flag and uses the availability rule. |
| A direct link still opens a disabled feature | Check the matching `GoRoute` for a `redirect` callback. An extension method only takes effect where it is called. Test the path with and without query parameters. |
| An override has no effect | Set the override when creating the container. Read the router from that same container. A direct `featureFlagsProvider` override bypasses the environment defaults. |
| Dart reports a non-exhaustive switch | The switch is missing a possible value. For a new `AppEnvironment`, update `FeatureFlags.forEnvironment`. For a new `AppRoute`, update `RouteAvailability.isAvailable`. Check other switches reported by `fvm flutter analyze`. |
