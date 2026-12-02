// EKSTRAK dari aplikasi PERSIS TIMES: lib/pages/home_page/helpers/compute_helpers.dart
// (_cjdnAwalBulan, _cjdnKeTanggal, hitungHariRayaIsolate — verbatim).
import 'package:persis_times/persis_times.dart';

int _cjdnAwalBulan(String key, int blnH, int thnH) {
  final double abq = switch (key) {
    'turki' => ab.abqTurki(blnH, thnH),
    'ummulqura' => ab.abqUmmulQura(blnH, thnH),
    _ => ab.abqMabims(blnH, thnH),
  };
  return (abq + 0.5).floor();
}

/// CJDN → DateTime lokal (tanggal saja). CJDN 2440588 = 1 Jan 1970.
DateTime _cjdnKeTanggal(int cjdn) {
  final d = DateTime.utc(1970, 1, 1).add(Duration(days: cjdn - 2440588));
  return DateTime(d.year, d.month, d.day);
}

/// Cari tanggal Masehi berikutnya untuk 1 Ramadan, 1 Syawal, 10 Dzulhijjah.
/// input: {'key': kalenderKey, 'ms': DateTime.now().millisecondsSinceEpoch}
Map<String, String> hitungHariRayaIsolate(Map<String, dynamic> input) {
  final key = input['key'] as String;
  final now = DateTime.fromMillisecondsSinceEpoch(input['ms'] as int);
  final today = DateTime(now.year, now.month, now.day);

  // Perkiraan tahun Hijriah saat ini (epoch Hijriah = CJDN 1948440)
  final cjdnToday = today.difference(DateTime(1970, 1, 1)).inDays + 2440588;
  final hyEst = ((cjdnToday - 1948440) / 354.367).floor() + 1;

  const targets = {
    'ramadan': (month: 9, day: 1),
    'fitri': (month: 10, day: 1),
    'adha': (month: 12, day: 10),
  };

  final out = <String, String>{};
  for (final e in targets.entries) {
    final t = e.value;
    // Cari tahun Hijriah pertama yang tanggalnya >= hari ini
    for (var hy = hyEst - 1; hy <= hyEst + 2; hy++) {
      final cjdn = _cjdnAwalBulan(key, t.month, hy) + (t.day - 1);
      final d = _cjdnKeTanggal(cjdn);
      if (!d.isBefore(today)) {
        out[e.key] = d.toIso8601String();
        break;
      }
    }
  }
  return out;
}

int cjdnAwalBulan(String key, int blnH, int thnH) =>
    _cjdnAwalBulan(key, blnH, thnH);
