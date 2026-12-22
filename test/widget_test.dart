// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:digital_streaming_explorer/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'accepts matching environments and rejects invalid or mismatched names',
    () {
      for (final env in AppEnvironment.values) {
        expect(AppEnvironment.resolve(env.name, env.name), env);
      }
      expect(
        () => AppEnvironment.resolve('unknown', null),
        throwsArgumentError,
      );
      expect(
        () => AppEnvironment.resolve('integration', 'production'),
        throwsStateError,
      );
    },
  );

  for (final (environment, label) in [
    (AppEnvironment.integration, 'INT'),
    (AppEnvironment.staging, 'STG'),
  ]) {
    testWidgets('${environment.name} displays a $label banner', (tester) async {
      await tester.pumpWidget(MyApp(environment: environment));

      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, label);
    });
  }

  testWidgets('production displays no environment banner', (tester) async {
    await tester.pumpWidget(
      const MyApp(environment: AppEnvironment.production),
    );

    expect(find.byType(Banner), findsNothing);
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const MyApp(environment: AppEnvironment.integration),
    );

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
