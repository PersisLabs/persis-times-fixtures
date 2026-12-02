import 'dart:convert';
import 'dart:io';

/// Normalisasi nilai agar bisa di-JSON-kan: NaN/±Infinity → string,
/// objek model → `toJson()`/`toMap()` bila ada, enum → `name`.
Object? norm(Object? v) {
  if (v == null || v is bool || v is String || v is int) return v;
  if (v is double) {
    if (v.isNaN) return 'NaN';
    if (v.isInfinite) return v > 0 ? 'Infinity' : '-Infinity';
    return v;
  }
  if (v is Enum) return v.name;
  if (v is List) return v.map(norm).toList();
  if (v is Map) return v.map((k, val) => MapEntry('$k', norm(val)));
  final dynamic d = v;
  try {
    return norm(d.toJson());
  } catch (_) {}
  try {
    return norm(d.toMap());
  } catch (_) {}
  return v.toString();
}

/// Satu kasus uji: nama fungsi, argumen, dan hasil dari package Dart asli.
/// Exception dicatat sebagai `{"error": "..."}`.
Map<String, Object?> kase(String fn, List<Object?> args, Object? Function() run) {
  Object? result;
  try {
    result = norm(run());
  } catch (e) {
    result = {'error': e.runtimeType.toString()};
  }
  return {'fn': fn, 'args': norm(args), 'result': result};
}

/// Tulis fixture ke `<outDir>/<area>.json` (outDir = argumen pertama, default ../fixtures).
void writeFixture(List<String> argv, String area, List<Map<String, Object?>> cases) {
  final outDir = argv.isNotEmpty ? argv.first : '../fixtures';
  final file = File('$outDir/$area.json');
  file.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(cases));
  stdout.writeln('${cases.length} kasus → ${file.path}');
}
