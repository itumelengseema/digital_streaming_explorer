import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/epic_stream_app.dart';

void main() {
  const name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: appFlavor ?? 'integration',
  );

  final config = AppConfig.fromEnvironment(name, appFlavor);

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const EpicStreamApp(),
    ),
  );
}
