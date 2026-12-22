import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/enums/app_environment.dart';

class EpicStreamApp extends ConsumerWidget {
  const EpicStreamApp({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final environment = ref.watch(appConfigProvider).environment;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: environment == AppEnvironment.production
          ? 'EpicStream'
          : 'EpicStream (${environment.name})',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      builder: (context, child) {
        if (environment == AppEnvironment.production) {
          return child!;
        }

        return Banner(
          message: environment == AppEnvironment.integration ? 'INT' : 'STG',
          location: BannerLocation.topStart,
          color: environment == AppEnvironment.integration
              ? Colors.green
              : Colors.orange,
          child: child,
        );
      },
    );
  }
}
