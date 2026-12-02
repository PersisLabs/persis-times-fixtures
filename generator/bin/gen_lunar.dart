// Generator fixture paritas gerhana Bulan: LunarEclipseService (lBesselian, lunarEclipseGlobal,
// lunarEclipseLocal, lunarEclipseGlobalRangeHijri, lunarEclipseLocalRangeHijri).
// Model Dart tidak punya toJson, jadi diserialisasi eksplisit di sini.
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_lunar.dart)
// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/model/lunar_eclipse/lunar_besselian_result.dart';
import 'package:persis_times/src/model/lunar_eclipse/lunar_eclipse_global_result.dart';
import 'package:persis_times/src/model/lunar_eclipse/lunar_eclipse_local_result.dart';
import 'package:persis_times/src/model/lunar_eclipse/lunar_eclipse_global_range_result.dart';
import 'package:persis_times/src/model/lunar_eclipse/lunar_eclipse_local_range_result.dart';
import 'package:persis_times_parity/fixture.dart';

Map<String, Object?>? serBody(EclipseEphemerisBody? b) =>
    b == null ? null : {'ra': b.ra, 'dec': b.dec, 'sd': b.sd, 'hp': b.hp};

Map<String, Object?>? serBessel(LunarBesselianResult? b) => b == null
    ? null
    : {
        'jde': b.jde,
        'deltaT': b.deltaT,
        't0': b.t0,
        'x': b.x,
        'y': b.y,
        'd': b.d,
        'f1': b.f1,
        'f2': b.f2,
        'sm': b.sm,
        'mu': b.mu,
        'hp': b.hp,
        'dm': b.dm,
        'isValid': b.isValid,
      };

Map<String, Object?>? serGlobal(LunarEclipseGlobalResult? r) => r == null
    ? null
    : {
        'isValid': r.isValid,
        'p1': r.p1,
        'u1': r.u1,
        'u2': r.u2,
        'mx': r.mx,
        'u3': r.u3,
        'u4': r.u4,
        'p4': r.p4,
        'durasiPenumbral': r.durasiPenumbral,
        'durasiUmbral': r.durasiUmbral,
        'durasiTotal': r.durasiTotal,
        'magnitudePenumbral': r.magnitudePenumbral,
        'magnitudeUmbral': r.magnitudeUmbral,
        'radiusPenumbral': r.radiusPenumbral,
        'radiusUmbral': r.radiusUmbral,
        'besselian': serBessel(r.besselian),
        'sun': serBody(r.sun),
        'moon': serBody(r.moon),
        'jenis': r.jenis,
      };

Map<String, Object?>? serLocal(LunarEclipseLocalResult? r) => r == null
    ? null
    : {
        'isValid': r.isValid,
        'ada': r.ada,
        'p1': r.p1,
        'u1': r.u1,
        'u2': r.u2,
        'mx': r.mx,
        'u3': r.u3,
        'u4': r.u4,
        'p4': r.p4,
        'azmP1': r.azmP1,
        'azmU1': r.azmU1,
        'azmU2': r.azmU2,
        'azmMx': r.azmMx,
        'azmU3': r.azmU3,
        'azmU4': r.azmU4,
        'azmP4': r.azmP4,
        'altP1': r.altP1,
        'altU1': r.altU1,
        'altU2': r.altU2,
        'altMx': r.altMx,
        'altU3': r.altU3,
        'altU4': r.altU4,
        'altP4': r.altP4,
        'durasiPenumbral': r.durasiPenumbral,
        'durasiUmbral': r.durasiUmbral,
        'durasiTotal': r.durasiTotal,
        'magnitudePenumbral': r.magnitudePenumbral,
        'magnitudeUmbral': r.magnitudeUmbral,
        'radiusPenumbral': r.radiusPenumbral,
        'radiusUmbral': r.radiusUmbral,
        'deltaT': r.deltaT,
        'besselian': serBessel(r.besselian),
        'sun': serBody(r.sun),
        'moon': serBody(r.moon),
        'jenis': r.jenis,
      };

Map<String, Object?> serGlobalSummary(LunarEclipseGlobalSummary r) => {
      'tahunHijri': r.tahunHijri,
      'bulanHijri': r.bulanHijri,
      'p1': r.p1,
      'u1': r.u1,
      'u2': r.u2,
      'mx': r.mx,
      'u3': r.u3,
      'u4': r.u4,
      'p4': r.p4,
      'durasiPenumbral': r.durasiPenumbral,
      'durasiUmbral': r.durasiUmbral,
      'durasiTotal': r.durasiTotal,
      'besselian': serBessel(r.besselian),
      'sun': serBody(r.sun),
      'moon': serBody(r.moon),
      'jenis': r.jenis,
    };

// Besselian tidak diulang di ringkasan lokal (sudah tercakup kasus lain) agar fixture kecil.
Map<String, Object?> serLocalSummary(LunarEclipseLocalSummary r) => {
      'tahunHijri': r.tahunHijri,
      'bulanHijri': r.bulanHijri,
      'p1': r.p1,
      'u1': r.u1,
      'u2': r.u2,
      'mx': r.mx,
      'u3': r.u3,
      'u4': r.u4,
      'p4': r.p4,
      'altP1': r.altP1,
      'altU1': r.altU1,
      'altU2': r.altU2,
      'altMx': r.altMx,
      'altU3': r.altU3,
      'altU4': r.altU4,
      'altP4': r.altP4,
      'azmP1': r.azmP1,
      'azmU1': r.azmU1,
      'azmU2': r.azmU2,
      'azmMx': r.azmMx,
      'azmU3': r.azmU3,
      'azmU4': r.azmU4,
      'azmP4': r.azmP4,
      'durasiPenumbral': r.durasiPenumbral,
      'durasiUmbral': r.durasiUmbral,
      'durasiTotal': r.durasiTotal,
      'magnitudePenumbral': r.magnitudePenumbral,
      'magnitudeUmbral': r.magnitudeUmbral,
      'radiusPenumbral': r.radiusPenumbral,
      'radiusUmbral': r.radiusUmbral,
      'deltaT': r.deltaT,
      'besselianJde': r.besselian?.jde,
      'sunData': serBody(r.sunData),
      'moonData': serBody(r.moonData),
      'jenis': r.jenis,
    };

void main(List<String> argv) {
  final svc = LunarEclipseService();
  final cases = <Map<String, Object?>>[];

  // [gLon, gLat, elev, pres, temp, tmZn]
  final locs = <List<double>>[
    [106.8, -6.2, 8.0, 1010.0, 27.0, 7.0], // Jakarta
    [39.826, 21.4225, 277.0, 1013.25, 30.0, 3.0], // Makkah
    [-0.1276, 51.5072, 11.0, 1013.25, 10.0, 0.0], // London
    [-157.86, 21.31, 5.0, 1013.25, 25.0, -10.0], // Honolulu (sering tidak bisa melihat)
  ];

  // Semua bulan 1445–1450 H (termasuk bulan tanpa gerhana → null).
  final months = <List<int>>[];
  for (int thn = 1445; thn <= 1450; thn++) {
    for (int bln = 1; bln <= 12; bln++) {
      months.add([bln, thn]);
    }
  }
  // Beberapa tahun jauh.
  for (final thn in [1000, 1300, 1600]) {
    for (int bln = 1; bln <= 12; bln++) {
      months.add([bln, thn]);
    }
  }

  for (final m in months) {
    final bln = m[0], thn = m[1];
    cases.add(kase('lBesselian', [bln, thn], () => serBessel(svc.lBesselian(bln, thn))));
    cases.add(kase('lunarEclipseGlobal', [
      {'blnH': bln, 'thnH': thn}
    ], () => serGlobal(svc.lunarEclipseGlobal(blnH: bln, thnH: thn))));
  }

  // Lokal: hanya bulan 1445–1450 H di semua lokasi.
  for (final m in months.where((m) => m[1] >= 1445 && m[1] <= 1450)) {
    final bln = m[0], thn = m[1];
    for (final l in locs) {
      final a = {
        'blnH': bln,
        'thnH': thn,
        'gLon': l[0],
        'gLat': l[1],
        'elev': l[2],
        'pres': l[3],
        'temp': l[4],
        'tmZn': l[5],
      };
      cases.add(kase('lunarEclipseLocal', [a], () {
        final r = svc.lunarEclipseLocal(
          blnH: bln,
          thnH: thn,
          gLon: l[0],
          gLat: l[1],
          elev: l[2],
          pres: l[3],
          temp: l[4],
          tmZn: l[5],
        );
        if (r == null) return null;
        // Besselian sudah diuji lewat lBesselian; simpan jde saja agar fixture kecil.
        final s = serLocal(r)!;
        s['besselian'] = {'jde': r.besselian?.jde};
        return s;
      }));
    }
  }

  // Rentang global.
  for (final r in [
    [1445, 1450],
    [1440, 1441],
    [1446, 1446],
    [1450, 1449], // rentang kosong
  ]) {
    cases.add(kase('lunarEclipseGlobalRangeHijri', [
      {'tahunAwalH': r[0], 'tahunAkhirH': r[1]}
    ], () => svc.lunarEclipseGlobalRangeHijri(tahunAwalH: r[0], tahunAkhirH: r[1]).map(serGlobalSummary).toList()));
  }

  // Rentang lokal: semua lokasi × kedua TimeScale.
  for (final l in locs) {
    for (final ts in TimeScale.values) {
      final a = {
        'tahunAwalH': 1445,
        'tahunAkhirH': 1450,
        'gLon': l[0],
        'gLat': l[1],
        'elev': l[2],
        'pres': l[3],
        'temp': l[4],
        'tmZn': l[5],
        'timeScale': ts,
      };
      cases.add(kase('lunarEclipseLocalRangeHijri', [a], () => svc
          .lunarEclipseLocalRangeHijri(
            tahunAwalH: 1445,
            tahunAkhirH: 1450,
            gLon: l[0],
            gLat: l[1],
            elev: l[2],
            pres: l[3],
            temp: l[4],
            tmZn: l[5],
            timeScale: ts,
          )
          .map(serLocalSummary)
          .toList()));
    }
  }
  // Rentang lokal kosong.
  cases.add(kase('lunarEclipseLocalRangeHijri', [
    {
      'tahunAwalH': 1450,
      'tahunAkhirH': 1449,
      'gLon': 106.8,
      'gLat': -6.2,
      'elev': 0.0,
      'pres': 1010.0,
      'temp': 27.0,
      'tmZn': 7.0,
      'timeScale': TimeScale.jdUT,
    }
  ], () => svc
      .lunarEclipseLocalRangeHijri(
        tahunAwalH: 1450,
        tahunAkhirH: 1449,
        gLon: 106.8,
        gLat: -6.2,
        elev: 0.0,
        pres: 1010.0,
        temp: 27.0,
        tmZn: 7.0,
        timeScale: TimeScale.jdUT,
      )
      .map(serLocalSummary)
      .toList()));

  writeFixture(argv, 'lunar', cases);
}
