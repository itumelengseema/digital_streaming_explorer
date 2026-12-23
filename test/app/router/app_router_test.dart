import 'package:digital_streaming_explorer/app/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('appRouterProvider', () {
    test('resolves a router with the home route as its initial route', () {
      final container = ProviderContainer.test();
      addTearDown(container.dispose);

      final router = container.read(appRouterProvider);

      expect(router, isA<GoRouter>());
      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(router.configuration.routes, hasLength(1));
      final route = router.configuration.routes.single;
      expect(route, isA<GoRoute>());
      expect((route as GoRoute).path, '/');
      expect(route.name, 'home');
    });

    test('resolves the registered home route by name', () {
      final container = ProviderContainer.test();
      addTearDown(container.dispose);

      final router = container.read(appRouterProvider);

      expect(router.namedLocation('home'), '/');
    });

    testWidgets('renders the registered route through a router widget', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsOneWidget);

      router.goNamed('home');
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
