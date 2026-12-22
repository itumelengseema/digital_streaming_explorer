import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:material_ui/material_ui.dart';

import 'app/EpicStreamApp.dart';

void main() {
  const name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: appFlavor ?? 'integration',
  );

  final config = AppConfig.fromEnvironment(name, appFlavor);

  runApp(EpicStreamApp(environment: config.environment));
}
