import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('EpicStream'))),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
