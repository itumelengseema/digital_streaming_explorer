import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10 = AppLocalizations.of(context);
    return Center(child: Text(l10.navAccount),);
  }
}
