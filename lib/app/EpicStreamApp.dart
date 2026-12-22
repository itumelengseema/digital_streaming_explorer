import 'package:material_ui/material_ui.dart';

import '../core/enums/app_environment.dart';

class EpicStreamApp extends StatelessWidget {
  const EpicStreamApp({super.key, required this.environment});

  final AppEnvironment environment;

  @override
  Widget build(BuildContext context) {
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
