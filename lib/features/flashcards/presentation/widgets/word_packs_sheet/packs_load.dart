part of '../word_packs_sheet.dart';

/// Shows the first level at once, then swaps in the full pack when ready.
extension _PacksLoad on _WordPacksSheetState {
  Future<void> _loadProgressive(
    ProgressiveWordPackSource source,
    String tag,
    String mineCode,
    int id,
  ) async {
    bool live() => mounted && id == _loadId;
    final mineFirst = source.loadProgressive(mineCode).first;
    final enFirst = source.loadProgressive('en').first;
    WordPack? learn;
    await for (final p in source.loadProgressive(packCode(tag))) {
      learn = p;
      final (mine, en) = await (mineFirst, enFirst).wait;
      if (!live()) return;
      _update(() {
        _data = (p, mine, en);
        _partial = p.isPartial;
      });
    }
    if (learn == null || !live()) return;
    try {
      final (mine, en) = await (source.load(mineCode), source.load('en')).wait;
      if (live()) _update(() => _data = (learn!, mine, en));
    } catch (_) {
      // Meanings of later levels fall back to English; adding stays possible.
    }
    if (live()) _update(() => _partial = false);
  }
}
