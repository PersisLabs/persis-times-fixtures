// Tulis manifest.json: versi package Dart sumber, skema, dan jumlah kasus per area.
//
//   dart run bin/manifest.dart [dir-fixtures] [file-manifest]
import 'dart:convert';
import 'dart:io';

void main(List<String> argv) {
  final dir = argv.isNotEmpty ? argv[0] : '../fixtures';
  final out = argv.length > 1 ? argv[1] : '../manifest.json';
  final lock = File('pubspec.lock').readAsStringSync();
  final version = RegExp(r'persis_times:[\s\S]*?version: "([^"]+)"').firstMatch(lock)!.group(1)!;
  final areas = <String, Object>{};
  final files = Directory(dir).listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  var total = 0;
  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final cases = (jsonDecode(f.readAsStringSync()) as List).length;
    total += cases;
    areas[name.replaceAll('.json', '')] = {'file': name, 'cases': cases};
  }
  final manifest = {
    'schema': 1,
    'source': {'package': 'persis_times', 'version': version, 'url': 'https://pub.dev/packages/persis_times/versions/$version'},
    'totalCases': total,
    'areas': areas,
  };
  File(out).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(manifest)}\n');
  stdout.writeln('$total kasus di ${areas.length} area → $out');
}
