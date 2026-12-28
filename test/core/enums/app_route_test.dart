import 'package:digital_streaming_explorer/core/enums/app_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRoute', () {
    test('defines the expected route names and paths', () {
      expect(
        {for (final route in AppRoute.values) route.name: route.path},
        {
          'home': '/',
          'search': '/search',
          'watchlist': '/watchlist',
          'account': '/account',
        },
      );
    });

    test('uses unique names and paths', () {
      expect(
        AppRoute.values.map((route) => route.name).toSet(),
        hasLength(AppRoute.values.length),
      );
      expect(
        AppRoute.values.map((route) => route.path).toSet(),
        hasLength(AppRoute.values.length),
      );
    });
  });
}
