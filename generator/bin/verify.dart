// Bandingkan fixture hasil regenerasi dengan fixture yang di-commit.
//
//   dart run bin/verify.dart <dir-acuan> <dir-baru>
//
// Angka dibandingkan dengan toleransi relatif 1e-9 (libm tiap OS bisa beda 1 ULP).
// Pengecualian: `lebar` jalur gerhana Matahari non-sentral bernilai degenerate (|v| > 1e5 km,
// bayangan tidak mengenai Bumi), sehingga hanya dicek bahwa keduanya sama-sama degenerate.
import 'dart:convert';
import 'dart:io';

const relTol = 1e-9;
final diffs = <String>[];

bool isDegenerate(String key, Object? v) => key == 'lebar' && v is num && v.abs() > 1e5;

void compare(Object? a, Object? b, String path, [String key = '']) {
  if (diffs.length >= 20) return;
  if (a is num && b is num) {
    if (isDegenerate(key, a) && isDegenerate(key, b)) return;
    final scale = a.abs() > 1 ? a.abs() : 1;
    if ((a - b).abs() > relTol * scale) diffs.add('$path: $a ≠ $b');
    return;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return diffs.add('$path: panjang ${a.length} ≠ ${b.length}');
    for (var i = 0; i < a.length; i++) compare(a[i], b[i], '$path[$i]', key);
    return;
  }
  if (a is Map && b is Map) {
    final keys = {...a.keys, ...b.keys};
    for (final k in keys) {
      if (!a.containsKey(k) || !b.containsKey(k)) {
        diffs.add('$path.$k: hanya ada di ${a.containsKey(k) ? 'acuan' : 'baru'}');
        continue;
      }
      compare(a[k], b[k], '$path.$k', '$k');
    }
    return;
  }
  if (a != b) diffs.add('$path: ${jsonEncode(a)} ≠ ${jsonEncode(b)}');
}

void main(List<String> argv) {
  if (argv.length != 2) {
    stderr.writeln('pemakaian: dart run bin/verify.dart <dir-acuan> <dir-baru>');
    exit(2);
  }
  final files = Directory(argv[0]).listSync().whereType<File>().map((f) => f.uri.pathSegments.last)
      .where((n) => n.endsWith('.json')).toList()..sort();
  var total = 0;
  for (final name in files) {
    final fresh = File('${argv[1]}/$name');
    if (!fresh.existsSync()) {
      diffs.add('$name: tidak dihasilkan ulang');
      continue;
    }
    final a = jsonDecode(File('${argv[0]}/$name').readAsStringSync());
    final b = jsonDecode(fresh.readAsStringSync());
    compare(a, b, name);
    if (a is List) total += a.length;
  }
  if (diffs.isNotEmpty) {
    stderr.writeln('Fixture berbeda:\n  ${diffs.join('\n  ')}');
    exit(1);
  }
  stdout.writeln('OK: ${files.length} file, $total kasus cocok (toleransi relatif $relTol).');
}
