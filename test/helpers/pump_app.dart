import 'package:digital_streaming_explorer/app/config/app_config.dart';
import 'package:digital_streaming_explorer/app/config/app_config_provider.dart';
import 'package:digital_streaming_explorer/app/epic_stream_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(WidgetTester tester, {required AppConfig config}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope prevents state leaking between pumps and tests.
      key: UniqueKey(),
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const EpicStreamApp(),
    ),
  );
}
