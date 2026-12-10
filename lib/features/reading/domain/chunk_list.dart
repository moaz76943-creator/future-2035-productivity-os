import 'dart:typed_data';

/// Read-aloud units of a text as `[start, end)` character offsets, kept in one
/// flat integer list so even a whole book costs little memory.
class ChunkList {
  ChunkList(this._bounds);

  static final empty = ChunkList(Int32List(0));

  final Int32List _bounds;

  int get length => _bounds.length ~/ 2;
  bool get isEmpty => _bounds.isEmpty;

  int start(int i) => _bounds[2 * i];
  int end(int i) => _bounds[2 * i + 1];

  /// Index of the unit that contains [offset], or the next one when the offset
  /// lies between two units. Clamped to the list; -1 when empty.
  int indexAt(int offset) {
    if (isEmpty) return -1;
    var lo = 0;
    var hi = length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (start(mid) <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    if (offset >= end(lo) && lo + 1 < length) return lo + 1;
    return lo;
  }
}
