import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/epic_stream_app.dart';
import 'package:digital_streaming_explorer/app/router/app_router.dart';
import 'package:digital_streaming_explorer/core/enums/app_environment.dart';
import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  group('EpicStreamApp', () {
    for (final environment in AppEnvironment.values) {
      testWidgets('uses injected ${environment.name} configuration', (
        tester,
      ) async {
        final config = AppConfig(environment: environment);

        await pumpApp(tester, config: config);

        expect(tester.takeException(), isNull);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(EpicStreamApp)),
        );
        expect(container.read(appConfigProvider), same(config));
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(
          app.title,
          environment == AppEnvironment.production
              ? 'EpicStream'
              : 'EpicStream (${environment.name})',
        );
        expect(app.debugShowCheckedModeBanner, isFalse);
        expect(app.routerConfig, same(container.read(appRouterProvider)));
      });
    }

    group('Environment banners', () {
      testWidgets('displays INT banner for integration', (tester) async {
        await pumpApp(
          tester,
          config: const AppConfig(environment: AppEnvironment.integration),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(Banner), findsOneWidget);
        final banner = tester.widget<Banner>(find.byType(Banner));

        expect(banner.message, 'INT');
        expect(banner.color, Colors.green);
        expect(banner.location, BannerLocation.topStart);
      });

      testWidgets('displays STG banner for staging', (tester) async {
        await pumpApp(
          tester,
          config: const AppConfig(environment: AppEnvironment.staging),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(Banner), findsOneWidget);
        final banner = tester.widget<Banner>(find.byType(Banner));

        expect(banner.message, 'STG');
        expect(banner.color, Colors.orange);
        expect(banner.location, BannerLocation.topStart);
      });

      testWidgets('does not display a banner in production', (tester) async {
        await pumpApp(
          tester,
          config: const AppConfig(environment: AppEnvironment.production),
        );

        // Regression: the production builder must handle an absent route child.
        expect(tester.takeException(), isNull);
        expect(find.byType(Banner), findsNothing);
      });
    });

    group('Localisation', () {
      testWidgets('registers English and the app and material_ui delegates', (
        tester,
      ) async {
        await pumpApp(
          tester,
          config: const AppConfig(environment: AppEnvironment.production),
        );

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.supportedLocales, const [Locale('en')]);
        expect(
          app.localizationsDelegates,
          containsAll(const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ]),
        );
      });

      for (final locale in const [Locale('en'), Locale('fr')]) {
        testWidgets('resolves English for device locale $locale', (
          tester,
        ) async {
          final dispatcher = tester.platformDispatcher;
          addTearDown(dispatcher.clearLocalesTestValue);
          dispatcher.localesTestValue = [locale];

          await pumpApp(
            tester,
            config: const AppConfig(environment: AppEnvironment.production),
          );
          await tester.pumpAndSettle();

          final context = tester.element(find.byType(Navigator));
          expect(Localizations.localeOf(context), const Locale('en'));

          final messages = AppLocalizations.of(context);
          expect(messages.navHome, 'Home');
          expect(messages.navSearch, 'Search');
          expect(messages.navWatchlist, 'Watchlist');
          expect(messages.navAccount, 'Account');
          expect(messages.retry, 'Retry');
        });
      }
    });
  });
}
