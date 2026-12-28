import 'package:digital_streaming_explorer/app/config/feature_flags.dart';
import 'package:digital_streaming_explorer/core/enums/app_route.dart';

extension RouteAvailability on AppRoute {
  bool isAvailable(FeatureFlags flags) {
    return switch (this) {
      AppRoute.home => true,
      AppRoute.search => true,
      AppRoute.watchlist => flags.watchlistEnabled,
      AppRoute.account => false,
    };
  }
}
