import 'package:digital_streaming_explorer/app/config/feature_flags_provider.dart';
import 'package:digital_streaming_explorer/app/config/route_availability.dart';
import 'package:digital_streaming_explorer/core/enums/app_route.dart';
import 'package:digital_streaming_explorer/features/account/views/account_screen.dart';
import 'package:digital_streaming_explorer/features/home/views/home_screen.dart';
import 'package:digital_streaming_explorer/features/search/views/search_screen.dart';
import 'package:digital_streaming_explorer/features/watchlist/views/watchlist_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final flags = ref.watch(featureFlagsProvider);

  final router = GoRouter(
    initialLocation: AppRoute.home.path,
    routes: [
      GoRoute(
        path: AppRoute.home.path,
        name: AppRoute.home.name,
        builder: (context, state) => const Scaffold(
          body: HomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoute.search.path,
        name: AppRoute.search.name,
        builder: (context, state) => const Scaffold(
          body: SearchScreen(),
        ),
      ),
      GoRoute(
        path: AppRoute.watchlist.path,
        name: AppRoute.watchlist.name,
        redirect: (context, state) {
          if (!AppRoute.watchlist.isAvailable(flags)) {
            return AppRoute.home.path;
          }

          return null;
        },
        builder: (context, state) => const Scaffold(
          body: WatchlistScreen(),
        ),
      ),
      GoRoute(
        path: AppRoute.account.path,
        name: AppRoute.account.name,
        builder: (context, state) => const Scaffold(
          body: AccountScreen(),
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});