import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../shared/widgets/dialogs.dart';
import '../application/reading_providers.dart';
import '../data/reading_import.dart';
import '../domain/language_detect.dart';
import '../domain/text_cleaner.dart';

Future<void> showAddTextSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _AddTextSheet(),
);

/// Paste or type a text (with a smart cleaner), or import a file.
class _AddTextSheet extends ConsumerStatefulWidget {
  const _AddTextSheet();

  @override
  ConsumerState<_AddTextSheet> createState() => _AddTextSheetState();
}

class _AddTextSheetState extends ConsumerState<_AddTextSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _source = 'paste';
  List<(String, int)> _chapters = const [];
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && mounted) setState(() => _body.text = data!.text!);
  }

  Future<void> _import() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final files = await FilePicker.pickFiles();
      if (files.isEmpty) return;
      final f = files.first;
      final bytes = await f.readAsBytes();
      final r = await ReadingImporter.fromFile(f.name, bytes);
      if (!mounted) return;
      final t = r.text;
      if (t == null) {
        showMessage(context, switch (r.problem!) {
          ImportProblem.encrypted => l10n.readingProblemEncrypted,
          ImportProblem.tooLarge => l10n.readingProblemTooLarge,
          ImportProblem.noText => l10n.wordsNone,
          ImportProblem.unsupported => l10n.importFailed,
        });
        return;
      }
      setState(() {
        _title.text = t.title;
        _body.text = t.text;
        _source = t.source;
        _chapters = t.chapters;
      });
      if (t.truncated) showMessage(context, l10n.readingTruncated);
    } on Object {
      if (mounted) showMessage(context, l10n.importFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    setState(() => _busy = true);
    final lang = detectReadingLanguage(body, fallbackTag: context.language.tag);
    final id = await ref.read(readingRepositoryProvider).create(
      title: _title.text,
      body: body,
      language: lang,
      source: _source,
      chapters: _chapters,
    );
    if (!mounted) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    unawaited(router.push(Routes.reader(id)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      children: [
        Text(l10n.readingAddText, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(controller: _title, decoration: InputDecoration(hintText: l10n.readingTitleHint)),
        const SizedBox(height: 8),
        TextField(
          controller: _body,
          minLines: 6,
          maxLines: 10,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(hintText: l10n.readingPasteHint),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => unawaited(_paste()),
              icon: const Icon(Icons.content_paste_rounded),
              label: Text(l10n.flashPasteCards),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => setState(() => _body.text = TextCleaner.clean(_body.text)),
              icon: const Icon(Icons.auto_fix_high_rounded),
              label: Text(l10n.readingCleanText),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => unawaited(_import()),
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(l10n.readingImportFile),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l10n.readingFormats(ReadingImporter.extensions.map((e) => '.$e').join('  ')),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 12),
        if (_busy) const LinearProgressIndicator(),
        FilledButton(
          onPressed: _busy ? null : () => unawaited(_save()),
          child: Text(l10n.readingSaveRead),
        ),
      ],
    );
  }
}
