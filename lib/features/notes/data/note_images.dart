import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/painting.dart' show AlignmentDirectional;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/time/clock.dart';

/// Picture references in note text: one line `![](img:<id>)`.
abstract final class NoteImageRefs {
  static final line = RegExp(r'^!\[[^\]]*\]\(img:([A-Za-z0-9_-]{1,64})\)\s*$');
  static final any = RegExp(r'!\[[^\]]*\]\(img:([A-Za-z0-9_-]{1,64})\)');

  /// Same as [line] but also captures the alt text, which carries the layout.
  static final lineFull = RegExp(r'^!\[([^\]]*)\]\(img:([A-Za-z0-9_-]{1,64})\)\s*$');

  static String markdown(String id, {NoteImageLayout layout = const NoteImageLayout()}) =>
      '![${layout.alt}](img:$id)';

  /// The layout written in the alt text of a picture line (`60c` = 60 % wide, centred).
  static NoteImageLayout layoutOf(String line) {
    final m = lineFull.firstMatch(line);
    return m == null ? const NoteImageLayout() : NoteImageLayout.parse(m.group(1)!);
  }

  /// [line] with a new layout (the picture id stays).
  static String withLayout(String line, NoteImageLayout layout) {
    final m = lineFull.firstMatch(line);
    return m == null ? line : markdown(m.group(2)!, layout: layout);
  }

  static Set<String> ids(String body) => {for (final m in any.allMatches(body)) m.group(1)!};
}

/// How a picture sits in a note: its width as a share of the page and which side it leans to.
/// Stored in the picture line's alt text (`![60e](img:ID)`), so notes stay plain text.
class NoteImageLayout {
  const NoteImageLayout({this.widthPct = 100, this.align = 'c'});

  /// 20..100.
  final int widthPct;

  /// `s` start, `c` centre, `e` end (they follow the reading direction).
  final String align;

  static const minPct = 20;

  factory NoteImageLayout.parse(String alt) {
    final m = RegExp(r'^(\d{1,3})([sce]?)$').firstMatch(alt.trim());
    if (m == null) return const NoteImageLayout();
    return NoteImageLayout(
      widthPct: int.parse(m.group(1)!).clamp(minPct, 100),
      align: m.group(2)!.isEmpty ? 'c' : m.group(2)!,
    );
  }

  NoteImageLayout copyWith({int? widthPct, String? align}) => NoteImageLayout(
    widthPct: (widthPct ?? this.widthPct).clamp(minPct, 100),
    align: align ?? this.align,
  );

  String get alt => widthPct == 100 && align == 'c' ? '' : '$widthPct$align';

  AlignmentDirectional get alignment => switch (align) {
    's' => AlignmentDirectional.centerStart,
    'e' => AlignmentDirectional.centerEnd,
    _ => AlignmentDirectional.center,
  };
}

/// Makes pictures small (upright, at most 1600 px, JPEG) on the phone.
abstract class ImageShrinker {
  /// Null when the bytes are not a picture.
  Future<Uint8List?> shrink(Uint8List bytes);
}

class ChannelImageShrinker implements ImageShrinker {
  static const _c = MethodChannel('future_os/image');
  @override
  Future<Uint8List?> shrink(Uint8List bytes) async {
    try {
      return await _c.invokeMethod<Uint8List>('shrink', {
        'bytes': bytes,
        'maxSide': 1600,
        'quality': 82,
      });
    } on Object {
      return null;
    }
  }
}

/// Tests and desktop: kept as is.
class MemoryImageShrinker implements ImageShrinker {
  @override
  Future<Uint8List?> shrink(Uint8List bytes) async => bytes.isEmpty ? null : bytes;
}

final imageShrinkerProvider = Provider<ImageShrinker>(
  (ref) => Platform.isAndroid ? ChannelImageShrinker() : MemoryImageShrinker(),
);

class NoteImagesRepository {
  NoteImagesRepository(this._db, this._clock);
  final AppDatabase _db;
  final Clock _clock;

  /// Largest picture kept (after shrinking).
  static const maxBytes = 3 * 1024 * 1024;

  Future<String> add(String noteId, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxBytes) throw const FormatException('size');
    final id = newId();
    await _db
        .into(_db.noteImages)
        .insert(
          NoteImagesCompanion.insert(
            id: id,
            noteId: noteId,
            bytes: bytes,
            createdAt: _clock.nowUtc(),
          ),
        );
    return id;
  }

  Future<Uint8List?> bytes(String id) async =>
      (await (_db.select(_db.noteImages)..where((i) => i.id.equals(id))).getSingleOrNull())?.bytes;

  /// Removes pictures of [noteId] that its text no longer shows.
  Future<int> removeUnused(String noteId, String body) {
    final keep = NoteImageRefs.ids(body);
    return (_db.delete(
      _db.noteImages,
    )..where((i) => i.noteId.equals(noteId) & i.id.isNotIn(keep.toList()))).go();
  }
}

final noteImagesRepositoryProvider = Provider<NoteImagesRepository>(
  (ref) => NoteImagesRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final noteImageProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, id) => ref.watch(noteImagesRepositoryProvider).bytes(id),
);
