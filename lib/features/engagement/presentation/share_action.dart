import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/share_text.dart';
import 'engagement_share.dart';

/// A quiet share icon for a screen's title bar. It shares [message] (by
/// default the general invitation); the text always ends with the app name's
/// invitation and the store link, and nothing is sent by the app itself.
class ShareAction extends StatelessWidget {
  const ShareAction({super.key, this.message});

  /// Builds the text for the current language; null shares the general invitation.
  final String Function(AppLocalizations l10n)? message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      key: const Key('shareAction'),
      tooltip: l10n.actionShare,
      icon: const Icon(Icons.ios_share_rounded),
      onPressed: () => shareText(context, (message ?? generalShareText)(l10n)),
    );
  }
}
