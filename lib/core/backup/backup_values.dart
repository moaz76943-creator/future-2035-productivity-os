import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';

/// A restored JSON value as an SQL variable (binary columns travel as {"\$b64": ...}).
Variable<Object> backupVariable(Object? v) => switch (v) {
  null => const Variable(null),
  final int i => Variable<int>(i),
  final double d => Variable<double>(d),
  final bool b => Variable<int>(b ? 1 : 0),
  final String s => Variable<String>(s),
  final Map<String, Object?> m when m[r'$b64'] is String => Variable<Uint8List>(
    base64Decode(m[r'$b64']! as String),
  ),
  _ => Variable<String>(v.toString()),
};
