import 'package:digital_streaming_explorer/app/config/feature_flags_provider.dart';
import 'package:digital_streaming_explorer/app/config/route_availability.dart';
import 'package:digital_streaming_explorer/core/enums/app_route.dart';
import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.navHome),
          TextButton(
            onPressed: () => context.pushNamed(AppRoute.search.name),
            child: Text(l10n.navSearch),
          ),
          if (AppRoute.watchlist.isAvailable(flags))
            TextButton(
              onPressed: () => context.pushNamed(AppRoute.watchlist.name),
              child: Text(l10n.navWatchlist),
            ),
          TextButton(
            onPressed: () => context.pushNamed(AppRoute.account.name),
            child: Text(l10n.navAccount),
          ),
        ],
      ),
    );
  }
}
