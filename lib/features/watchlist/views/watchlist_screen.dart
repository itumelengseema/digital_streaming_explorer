import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(child: Text(l10n.navWatchlist));
  }
}
