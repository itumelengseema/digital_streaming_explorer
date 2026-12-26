import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/router/app_router.dart';
import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/enums/app_environment.dart';

class EpicStreamApp extends ConsumerWidget {
  const EpicStreamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final environment = ref.watch(appConfigProvider).environment;

    final isProduction = environment == AppEnvironment.production;
    final isIntegration = environment == AppEnvironment.integration;

    return MaterialApp.router(
      routerConfig: router,
      // Flutter 3.50 generates legacy UI delegates. Use material_ui's set
      // so Material and Cupertino controls follow new catalogue locales.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      title: isProduction ? 'EpicStream' : 'EpicStream (${environment.name})',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      builder: isProduction
          ? null
          : (context, child) {
              return Banner(
                message: isIntegration ? 'INT' : 'STG',
                location: BannerLocation.topStart,
                color: isIntegration ? Colors.green : Colors.orange,
                shadow: const BoxShadow(),
                child: child,
              );
            },
    );
  }
}
