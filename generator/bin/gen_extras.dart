// Generator fixture paritas rumus level APLIKASI (src/extras): visibility engine, Kastner,
// Vincenty (jarak safar), kurva visib, hari raya/Ramadan, fase Bulan setahun, lingkaran
// kontak gerhana Bulan. Sumber Dart = salinan/ekstrak file aplikasi di lib/app/.
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_extras.dart)
import 'package:persis_times/persis_times.dart';
import 'package:persis_times_parity/app/hari_raya.dart' as hr;
import 'package:persis_times_parity/app/jarak_safar.dart' as js;
import 'package:persis_times_parity/app/kastner_calculator.dart';
import 'package:persis_times_parity/app/kurva_visib.dart' as kv;
import 'package:persis_times_parity/app/lunar_eclipse_map_service.dart';
import 'package:persis_times_parity/app/moon_phase_events.dart' as mp;
import 'package:persis_times_parity/app/ramadan_helper.dart';
import 'package:persis_times_parity/app/visibility_engine.dart' as ve;
import 'package:persis_times_parity/fixture.dart';

Map<String, Object?> kastnerMap(KastnerResult r) => {
      'mode': r.mode.name,
      'namaBulan': r.namaBulan,
      'thnH': r.thnH,
      'lokasi': r.lokasi,
      'masehi': r.masehi,
      'sunsetStr': r.sunsetStr,
      'menit': r.menit,
      'dm': r.dm,
      'twSipil': r.twSipil,
      'twNaut': r.twNaut,
      'twAstro': r.twAstro,
      'firstStr': r.firstStr,
      'maxStr': r.maxStr,
      'csv': r.toCsv(),
    };

Future<void> main(List<String> argv) async {
  final cases = <Map<String, Object?>>[];

  // ══ 1. VISIBILITY ENGINE ═════════════════════════════════════════
  // Rumus kriteria murni
  final arcvs = [-2.0, 0.0, 3.5, 7.25, 12.0, 20.0];
  final ws = [0.0, 0.1, 0.27, 0.6, 1.2, 3.0];
  final dazs = [0.0, 2.5, 7.0, 15.0, 30.0];
  for (final a in arcvs) {
    for (final w in ws) {
      cases.add(kase('ve.qOdeh', [a, w], () => ve.pQOdeh(a, w)));
      cases.add(kase('ve.qYallop', [a, w], () => ve.pQYallop(a, w)));
      cases.add(kase('ve.bruin', [a, w], () => ve.pBruin(a, w)));
    }
    for (final d in dazs) {
      cases.add(kase('ve.maunder', [a, d], () => ve.pMaunder(a, d)));
      cases.add(kase('ve.saao', [a, d], () => ve.pSaao(a, d)));
    }
  }
  // Bisection generik
  for (final c in [
    [1.0, 0.0, 0.0, 999.0],
    [-1.0, 10.0, 0.0, 999.0],
    [0.01, 5.0, 0.0, 999.0],
    [0.01, -5.0, 0.0, 999.0],
    [-1.0, 0.0, 0.0, 50.0],
    [1.0, 0.0, 0.0, -100.0],
  ]) {
    cases.add(kase('ve.bisectLinear', c,
        () => ve.pBisectLinear(c[0], c[1], c[2], c[3])));
  }

  // Ijtimak & tanggal acuan: Ramadan 1447 (Feb 2026), Syawal 1447 (Mar 2026)
  final months = [
    [9, 1447],
    [10, 1447]
  ];
  for (final a in ['meeus', 'vsop']) {
    for (final mt in months) {
      final pre = PetaVisibilitasService().preHitung(blnH: mt[0], thnH: mt[1]);
      final jdIjt = pre.jdIjtimak;
      final jdc = JulianDay();
      for (final tbh in [0, 1]) {
        final jdH = jdIjt + tbh;
        final t = int.parse(jdc.jdkm(jdH, 0.0, 'TGL'));
        final b = int.parse(jdc.jdkm(jdH, 0.0, 'BLN'));
        final y = int.parse(jdc.jdkm(jdH, 0.0, 'THN'));
        for (final lat in [60.0, 21.4, -6.2, -45.0, 75.0]) {
          for (final lon in [-150.0, -40.0, 39.8, 106.8]) {
            cases.add(kase('ve.calcSunset', [t, b, y, lat, lon, a],
                () => ve.pCalcSunset(t, b, y, lat, lon, a)));
            cases.add(kase('ve.sunsetValues', [t, b, y, lat, lon, jdIjt, a],
                () => ve.pSunsetValues(t, b, y, lat, lon, jdIjt, a)));
            cases.add(kase('ve.ghurub00UTCode', [t, b, y, lat, lon, a],
                () => ve.pGhurub00UTCode(t, b, y, lat, lon, a)));
          }
        }
        if (a == 'meeus') {
          for (final lat in [45.0, 0.0, -30.0]) {
            cases.add(kase('ve.bisectMoonAlt0', [t, b, y, lat, a],
                () => ve.pBisectMoonAlt0(t, b, y, lat, a)));
            cases.add(kase(
                've.bisectIjtimakTopo',
                [t, b, y, lat, mt[0], mt[1], a],
                () => ve.pBisectIjtimakTopo(t, b, y, lat, mt[0], mt[1], a)));
            cases.add(kase('ve.bisectAltLine', [t, b, y, lat, 3.0, a],
                () => ve.pBisectAltLine(t, b, y, lat, 3.0, a)));
            cases.add(kase('ve.bisectSunset00UT', [t, b, y, lat, a],
                () => ve.pBisectSunset00UT(t, b, y, lat, a)));
          }
        }
      }
      for (final hm in [-18.0, -20.0]) {
        cases.add(kase('ve.calcFajarNZUTC', [jdIjt, hm, a],
            () => ve.pCalcFajarNZUTC(jdIjt, hm, a)));
      }
    }
  }

  // Peta lengkap (grid kecil: latStep 20 → 7 baris)
  const methods = [
    'Odeh',
    'Yallop',
    'Maunder',
    'SAAO',
    'Bruin',
    'IR MABIMS',
    'IR Turki/KHGT',
    'Tidak Dikenal',
  ];
  Future<void> addVis(int blnH, int thnH, int tbh, String m, String ak,
      double step) async {
    final params = {
      'blnH': blnH,
      'thnH': thnH,
      'tbhHari': tbh,
      'latStep': step,
      'method': m,
      'subuhAngle': -18.0,
      'akurasi': ak,
    };
    Object? res;
    try {
      res = norm(await ve.computeVisibilityIsolate(params));
    } catch (e) {
      res = {'error': e.runtimeType.toString()};
    }
    cases.add({
      'fn': 've.computeVisibility',
      'args': [params],
      'result': res,
    });
  }

  for (final m in methods) {
    await addVis(9, 1447, 0, m, 'Akurasi Sedang', 20.0);
    await addVis(9, 1447, 1, m, 'Akurasi Sedang', 20.0);
  }
  await addVis(10, 1447, 0, 'IR Turki/KHGT', 'Akurasi Sedang', 13.0);
  await addVis(10, 1447, 0, 'Odeh', 'Akurasi Tinggi', 26.0);
  await addVis(9, 1447, 0, 'IR Turki/KHGT', 'Akurasi Tinggi', 26.0);

  // ══ 2. KASTNER ═══════════════════════════════════════════════════
  final obsList = [
    const KastnerObserver(
        name: 'INDONESIA Bandung', lat: -6.9175, lon: 107.6191, elev: 700),
    const KastnerObserver(
        name: 'Pelabuhan Ratu, KABUPATEN Sukabumi',
        lat: -7.0,
        lon: 106.5,
        tz: 7,
        temp: 27,
        pres: 1005),
    const KastnerObserver(
        name: 'SAUDI ARABIA Makkah Al Mukarramah',
        lat: 21.4225,
        lon: 39.8262,
        elev: 277,
        tz: 3),
  ];
  for (final mode in KastnerMode.values) {
    for (final o in obsList) {
      for (final th in [
        [9, 1447, 1],
        [10, 1447, 0],
      ]) {
        final inp = KastnerInput(
          blnH: th[0],
          thnH: th[1],
          tambahHari: th[2],
          jumlahMenit: 90,
          mode: mode,
          obs: o,
          sky: const KastnerOptics(),
          hilal: const KastnerOptics(d: 100, m: 20, thetaS: 30),
        );
        final args = {
          'blnH': th[0],
          'thnH': th[1],
          'tambahHari': th[2],
          'jumlahMenit': 90,
          'mode': mode.name,
          'obs': {
            'name': o.name,
            'lat': o.lat,
            'lon': o.lon,
            'elev': o.elev,
            'tz': o.tz,
            'temp': o.temp,
            'pres': o.pres
          },
          'sky': <String, double>{},
          'hilal': {'d': 100.0, 'm': 20.0, 'thetaS': 30.0},
        };
        cases.add(kase('ks.hitung', [args],
            () => kastnerMap(KastnerCalculator.hitung(inp))));
      }
    }
  }
  // Matahari tidak terbenam (lintang 80° U, Juni 2026) → StateError
  {
    final inp = KastnerInput(
      blnH: 1,
      thnH: 1448,
      tambahHari: 0,
      jumlahMenit: 10,
      mode: KastnerMode.kasatMata,
      obs: const KastnerObserver(name: 'X Kutub', lat: 80, lon: 15, tz: 1),
      sky: const KastnerOptics(),
      hilal: const KastnerOptics(),
    );
    cases.add(kase(
        'ks.hitung',
        [
          {
            'blnH': 1,
            'thnH': 1448,
            'tambahHari': 0,
            'jumlahMenit': 10,
            'mode': 'kasatMata',
            'obs': {'name': 'X Kutub', 'lat': 80.0, 'lon': 15.0, 'tz': 1.0},
            'sky': <String, double>{},
            'hilal': <String, double>{},
          }
        ],
        () => kastnerMap(KastnerCalculator.hitung(inp))));
  }
  for (final o in [
    const KastnerOptics(),
    const KastnerOptics(n: 4, t: 0.9, dsD: 0.3, usia: 60, d: 200, m: 100, thetaS: 5),
    const KastnerOptics(usia: 70, d: 50, m: 7),
  ]) {
    cases.add(kase('ks.optics', [
      {'n': o.n, 't': o.t, 'dsD': o.dsD, 'usia': o.usia, 'd': o.d, 'm': o.m, 'thetaS': o.thetaS}
    ], () => {'ft': o.ft, 'de': o.de, 'dm': o.dm, 'fp': o.fp, 'fa': o.fa, 'fm': o.fm, 'fr': o.fr}));
  }
  for (final s in [
    'INDONESIA Bandung',
    'INDONESIA Banda Aceh',
    'INDONESIA Kota Bandar Lampung',
    'Bandung',
    'A B C D E',
    'Banda Aceh, Aceh',
    '  KABUPATEN Bandung,  , Jawa Barat ,',
    'INDONESIA KOTA Bandung',
  ]) {
    cases.add(kase('ks.gabungkanKata', [s], () => gabungkanKata(s)));
    cases.add(kase('ks.lokasiUntukJudul', [s], () => lokasiUntukJudul(s)));
  }

  // ══ 3. VINCENTY ══════════════════════════════════════════════════
  final pairs = [
    [-6.917464, 107.619123, -6.971087, 107.517437],
    [-6.2, 106.8, 21.4225, 39.8262],
    [51.5, -0.12, 40.71, -74.0],
    [0.0, 0.0, 0.0, 1.0],
    [10.0, 20.0, 10.0, 20.0],
    [0.0, 0.0, 0.5, 179.7], // hampir antipodal
    [-33.86, 151.2, 35.68, 139.69],
    [89.0, 0.0, -89.0, 180.0],
  ];
  for (final p in pairs) {
    for (final opt in ['Dist', 'QtoP', 'PtoQ', 'x']) {
      cases.add(kase('vc.vincentyLokasi1', [p[3], p[2], p[0], p[1], opt],
          () => js.vincentyLokasi1(p[3], p[2], p[0], p[1], opt)));
    }
    cases.add(kase('vc.hitungKm', p, () => js.hitungKm(p[0], p[1], p[2], p[3])));
  }
  for (final t in [
    '-6.917464, 107.619123',
    '6° 58′ 15.87″ LS | 107° 31′ 2.77″ BT',
    "6°58'15.87\"S 107°31'2.77\"E",
    '21° 25′ N, 39° 49′ E',
    '107° BT 6° LS',
    'lat 12 lon',
    'abc',
    '1.5 2.5 3.5',
    '6° lu 107° bt',
  ]) {
    cases.add(kase('vc.parseKoordinat', [t], () => js.parseKoordinat(t)));
  }

  // ══ 4. KURVA VISIB ═══════════════════════════════════════════════
  for (final h in [-5.0, -1.0, -0.5, 0.0, 0.3, 1.0, 2.5, 5.0, 10.0, 30.0]) {
    cases.add(kase('kv.toMari', [h], () => kv.kvToMari(h)));
    cases.add(kase('kv.fromMari', [h], () => kv.kvFromMari(h)));
    for (final daz in [-8.0, 0.0, 4.0, 12.0]) {
      cases.add(kase('kv.odehQ', [h, daz, -0.83, 0.26],
          () => kv.kvOdehQ(h, daz, -0.83, 0.26)));
    }
    for (final e in [3.0, 6.4, 9.9]) {
      cases.add(kase('kv.dazAt', [h, e, -0.9], () => kv.kvDazAt(h, e, -0.9)));
    }
  }
  for (final daz in [0.0, 5.0, 10.0, 20.0, 40.0]) {
    for (final thr in [5.65, 2.0, -0.96, 60.0, -30.0]) {
      cases.add(kase('kv.odeh', [daz, thr, -0.85, 0.258],
          () => kv.kvOdeh(daz, thr, -0.85, 0.258)));
    }
  }
  final cities = [
    {'key': 'Jakarta|DKI', 'name': 'Jakarta', 'prov': 'DKI', 'lat': -6.2, 'lon': 106.8},
    {'key': 'Banda Aceh|Aceh', 'name': 'Banda Aceh', 'prov': 'Aceh', 'lat': 5.55, 'lon': 95.32},
    {'key': 'Makkah|Saudi', 'name': 'Makkah', 'prov': 'Saudi', 'lat': 21.4225, 'lon': 39.8262, 'tz': 3.0},
    {'key': 'LA|USA', 'name': 'Los Angeles', 'prov': 'USA', 'lat': 34.05, 'lon': -118.24, 'tz': -8.0},
    {'key': 'me', 'name': 'Lokasi Saya', 'prov': 'Manual', 'lat': -7.0, 'lon': 110.4, 'elev': 500.0, 'tz': 7.0},
  ];
  for (final mt in [
    [9, 1447, 0],
    [9, 1447, 1],
    [10, 1447, 0],
    [12, 1447, 0],
  ]) {
    final p = {'blnH': mt[0], 'thnH': mt[1], 'tbhHari': mt[2], 'cities': cities};
    cases.add(kase('kv.compute', [p], () => kv.kvCompute(p)));
  }

  // ══ 5. HARI RAYA & RAMADAN ═══════════════════════════════════════
  for (final key in ['mabims', 'turki', 'ummulqura', 'lain']) {
    for (final d in [
      [2026, 1, 15],
      [2026, 2, 18],
      [2026, 2, 19],
      [2026, 3, 21],
      [2026, 5, 27],
      [2026, 5, 28],
      [2026, 12, 2],
      [2030, 7, 1],
    ]) {
      final ms = DateTime(d[0], d[1], d[2], 12).millisecondsSinceEpoch;
      cases.add(kase('hr.hitungHariRaya', [key, d[0], d[1], d[2]],
          () => hr.hitungHariRayaIsolate({'key': key, 'ms': ms})));
    }
    for (final bt in [
      [9, 1447],
      [10, 1447],
      [12, 1447],
      [1, 1448],
    ]) {
      cases.add(kase('hr.cjdnAwalBulan', [key, bt[0], bt[1]],
          () => hr.cjdnAwalBulan(key, bt[0], bt[1])));
    }
    final rh = RamadanHelper();
    for (final d in [
      [16, 2, 2026],
      [17, 2, 2026],
      [18, 2, 2026],
      [19, 2, 2026],
      [18, 3, 2026],
      [19, 3, 2026],
      [20, 3, 2026],
      [31, 12, 2026],
      [32, 1, 2026],
    ]) {
      cases.add(kase('hr.isRamadanMalam', [d[0], d[1], d[2], key],
          () => rh.isRamadanMalam(d[0], d[1], d[2], key)));
    }
  }

  // ══ 6. FASE BULAN SETAHUN ════════════════════════════════════════
  for (final yt in [
    [2026, 7.0],
    [2025, 0.0],
    [2000, -5.0],
  ]) {
    final y = yt[0].toInt();
    final tz = yt[1].toDouble();
    cases.add(kase('mp.computeYearEvents', [y, tz], () {
      return mp.computeYearEvents(y, tz)
          .map((e) => {
                'tahun': e.date.year,
                'bulan': e.date.month,
                'tanggal': e.date.day,
                'hour': e.hour,
                'kind': e.kind,
              })
          .toList();
    }));
  }

  // ══ 7. LINGKARAN KONTAK GERHANA BULAN ════════════════════════════
  // JD contoh di sekitar gerhana Bulan total 3 Mar 2026 (subsampel tiap 45 titik).
  final contacts = {
    'p1': 2461102.8,
    'u1': 2461102.85,
    'u2': null,
    'mx': 2461102.98,
    'u3': double.nan,
    'u4': 2461103.1,
    'p4': 2461103.15,
  };
  cases.add(kase('le.buildContactCircles', [contacts], () {
    final circles = LunarEclipseMapService()
        .buildContactCircles((k) => contacts[k]);
    return circles
        .map((c) => {
              'key': c.key,
              'n': c.points.length,
              'points': [
                for (var i = 0; i < c.points.length; i += 45) c.points[i]
              ],
              'segments': LunarEclipseMapService.splitAtAntimeridian(c.points)
                  .map((s) => s.length)
                  .toList(),
            })
        .toList();
  }));

  writeFixture(argv, 'extras', cases);
}
