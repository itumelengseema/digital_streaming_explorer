import 'package:digital_streaming_explorer/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('startup supplies the default integration configuration', (
    tester,
  ) async {
    app.main();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      'EpicStream (integration)',
    );
    expect(tester.widget<Banner>(find.byType(Banner)).message, 'INT');
  });
}
