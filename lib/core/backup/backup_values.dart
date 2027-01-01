import 'dart:convert';

import 'package:drift/drift.dart';

/// A restored JSON value as an SQL variable (binary columns travel as {"\$b64": ...}).
Variable<Object> backupVariable(Object? v) => switch (v) {
  null => const Variable(null),
  final int i => Variable<int>(i),
  final double d => Variable<double>(d),
  final bool b => Variable<int>(b ? 1 : 0),
  final String s => Variable<String>(s),
  final Map<String, Object?> m when m.length == 1 && m[r'$b64'] is String =>
    Variable<Uint8List>(base64Decode(m[r'$b64']! as String)),
  // A list, a stray object or a map with extra keys beside $b64 is a
  // corrupted or hand-edited backup: refuse it instead of storing its
  // toString() as text in a typed column.
  _ => throw const FormatException('backup value has no column type'),
};
