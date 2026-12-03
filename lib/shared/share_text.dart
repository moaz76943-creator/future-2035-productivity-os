import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/gen/app_localizations.dart';
import 'widgets/dialogs.dart';

/// The official Google Play page of the app, added to every share message.
const appDownloadLink = 'https://play.google.com/store/apps/details?id=com.deepfocus.study';

/// Opens the system share sheet with [text]. Nothing is sent anywhere by the
/// app itself (no account, no tracking). If the phone has no share target the
/// text is copied instead, so it is never lost.
Future<void> shareText(BuildContext context, String text) async {
  final l10n = AppLocalizations.of(context);
  try {
    await SharePlus.instance.share(ShareParams(text: text));
  } on Object {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, l10n.exportCopied);
  }
}

/// Shares [content] as a small JSON file named [name] (a deck another copy of
/// the app opens directly) with an optional invitation [message]. Falls back to sharing the text, then to copying.
Future<void> shareJsonFile(
  BuildContext context,
  String name,
  String content, {
  String? message,
}) async {
  try {
    final safe = name.replaceAll(RegExp(r'[^\p{L}\p{N}_-]+', unicode: true), '_');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${safe.isEmpty ? 'deck' : safe}.json');
    await file.writeAsString(content, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: name,
        text: message,
      ),
    );
  } on Object {
    if (context.mounted) await shareText(context, content);
  }
}
