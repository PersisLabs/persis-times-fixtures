// Generator fixture paritas SolarEclipseService (gerhana Matahari: Besselian, global, lokal, range Hijriah).
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_solar.dart)
// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/model/solar_eclipse/solar_besselian_result.dart';
import 'package:persis_times/src/model/solar_eclipse/solar_eclipse_global_result.dart';
import 'package:persis_times/src/model/solar_eclipse/solar_eclipse_global_range_result.dart';
import 'package:persis_times/src/model/solar_eclipse/solar_eclipse_local_result.dart';
import 'package:persis_times/src/model/solar_eclipse/solar_eclipse_local_range_result.dart';
import 'package:persis_times_parity/fixture.dart';

// Model Dart tidak punya toJson: serialisasi eksplisit.
Map<String, Object?>? besselJson(SolarBesselianResult? b) {
  if (b == null) return null;
  return {
    'jde': b.jde,
    'deltaT': b.deltaT,
    't0': b.t0,
    'x': b.x,
    'y': b.y,
    'd': b.d,
    'mu': b.mu,
    'l1': b.l1,
    'l2': b.l2,
    'tanf1': b.tanf1,
    'tanf2': b.tanf2,
    'isValid': b.isValid,
  };
}

Map<String, Object?>? ephJson(double? ra, double? dec, double? sd, double? hp, bool isNull) {
  if (isNull) return null;
  return {'ra': ra, 'dec': dec, 'sd': sd, 'hp': hp};
}

Map<String, Object?>? globalJson(SolarEclipseGlobalResult? r) {
  if (r == null) return null;
  return {
    'ada': r.ada,
    'keterangan': r.keterangan,
    'besselian': besselJson(r.besselian),
    'p1TD': r.p1TD,
    'u1TD': r.u1TD,
    'c1TD': r.c1TD,
    'u2TD': r.u2TD,
    'p2TD': r.p2TD,
    'mxTD': r.mxTD,
    'p3TD': r.p3TD,
    'u3TD': r.u3TD,
    'c2TD': r.c2TD,
    'u4TD': r.u4TD,
    'p4TD': r.p4TD,
    'p1UT': r.p1UT,
    'u1UT': r.u1UT,
    'c1UT': r.c1UT,
    'u2UT': r.u2UT,
    'p2UT': r.p2UT,
    'mxUT': r.mxUT,
    'p3UT': r.p3UT,
    'u3UT': r.u3UT,
    'c2UT': r.c2UT,
    'u4UT': r.u4UT,
    'p4UT': r.p4UT,
    'lonP1': r.lonP1,
    'lonU1': r.lonU1,
    'lonC1': r.lonC1,
    'lonU2': r.lonU2,
    'lonP2': r.lonP2,
    'lonMx': r.lonMx,
    'lonP3': r.lonP3,
    'lonU3': r.lonU3,
    'lonC2': r.lonC2,
    'lonU4': r.lonU4,
    'lonP4': r.lonP4,
    'latP1': r.latP1,
    'latU1': r.latU1,
    'latC1': r.latC1,
    'latU2': r.latU2,
    'latP2': r.latP2,
    'latMx': r.latMx,
    'latP3': r.latP3,
    'latU3': r.latU3,
    'latC2': r.latC2,
    'latU4': r.latU4,
    'latP4': r.latP4,
    'azmP1': r.azmP1,
    'azmU1': r.azmU1,
    'azmC1': r.azmC1,
    'azmU2': r.azmU2,
    'azmP2': r.azmP2,
    'azmMx': r.azmMx,
    'azmP3': r.azmP3,
    'azmU3': r.azmU3,
    'azmC2': r.azmC2,
    'azmU4': r.azmU4,
    'azmP4': r.azmP4,
    'altP1': r.altP1,
    'altU1': r.altU1,
    'altC1': r.altC1,
    'altU2': r.altU2,
    'altP2': r.altP2,
    'altMx': r.altMx,
    'altP3': r.altP3,
    'altU3': r.altU3,
    'altC2': r.altC2,
    'altU4': r.altU4,
    'altP4': r.altP4,
    'magnitude': r.magnitude,
    'jenis': r.jenis,
    'durasiTotalitas': r.durasiTotalitas,
    'lebar': r.lebar,
    'sunEphemeris': ephJson(r.sunEphemeris?.ra, r.sunEphemeris?.dec, r.sunEphemeris?.sd, r.sunEphemeris?.hp, r.sunEphemeris == null),
    'moonEphemeris': ephJson(r.moonEphemeris?.ra, r.moonEphemeris?.dec, r.moonEphemeris?.sd, r.moonEphemeris?.hp, r.moonEphemeris == null),
  };
}

Map<String, Object?>? globalSumJson(SolarEclipseGlobalSummary? r) {
  if (r == null) return null;
  return {
    'tahunHijri': r.tahunHijri,
    'bulanHijri': r.bulanHijri,
    'p1TD': r.p1TD,
    'u1TD': r.u1TD,
    'c1TD': r.c1TD,
    'u2TD': r.u2TD,
    'p2TD': r.p2TD,
    'mxTD': r.mxTD,
    'p3TD': r.p3TD,
    'u3TD': r.u3TD,
    'c2TD': r.c2TD,
    'u4TD': r.u4TD,
    'p4TD': r.p4TD,
    'p1UT': r.p1UT,
    'u1UT': r.u1UT,
    'c1UT': r.c1UT,
    'u2UT': r.u2UT,
    'p2UT': r.p2UT,
    'mxUT': r.mxUT,
    'p3UT': r.p3UT,
    'u3UT': r.u3UT,
    'c2UT': r.c2UT,
    'u4UT': r.u4UT,
    'p4UT': r.p4UT,
    'lonP1': r.lonP1,
    'lonU1': r.lonU1,
    'lonC1': r.lonC1,
    'lonU2': r.lonU2,
    'lonP2': r.lonP2,
    'lonMx': r.lonMx,
    'lonP3': r.lonP3,
    'lonU3': r.lonU3,
    'lonC2': r.lonC2,
    'lonU4': r.lonU4,
    'lonP4': r.lonP4,
    'latP1': r.latP1,
    'latU1': r.latU1,
    'latC1': r.latC1,
    'latU2': r.latU2,
    'latP2': r.latP2,
    'latMx': r.latMx,
    'latP3': r.latP3,
    'latU3': r.latU3,
    'latC2': r.latC2,
    'latU4': r.latU4,
    'latP4': r.latP4,
    'azmP1': r.azmP1,
    'azmU1': r.azmU1,
    'azmC1': r.azmC1,
    'azmU2': r.azmU2,
    'azmP2': r.azmP2,
    'azmMx': r.azmMx,
    'azmP3': r.azmP3,
    'azmU3': r.azmU3,
    'azmC2': r.azmC2,
    'azmU4': r.azmU4,
    'azmP4': r.azmP4,
    'altP1': r.altP1,
    'altU1': r.altU1,
    'altC1': r.altC1,
    'altU2': r.altU2,
    'altP2': r.altP2,
    'altMx': r.altMx,
    'altP3': r.altP3,
    'altU3': r.altU3,
    'altC2': r.altC2,
    'altU4': r.altU4,
    'altP4': r.altP4,
    'magnitude': r.magnitude,
    'durasiTotalitas': r.durasiTotalitas,
    'lebar': r.lebar,
    'jenis': r.jenis,
    'besselian': besselJson(r.besselian),
    'sunEphemeris': ephJson(r.sunEphemeris?.ra, r.sunEphemeris?.dec, r.sunEphemeris?.sd, r.sunEphemeris?.hp, r.sunEphemeris == null),
    'moonEphemeris': ephJson(r.moonEphemeris?.ra, r.moonEphemeris?.dec, r.moonEphemeris?.sd, r.moonEphemeris?.hp, r.moonEphemeris == null),
  };
}

Map<String, Object?>? localJson(SolarEclipseLocalResult? r) {
  if (r == null) return null;
  return {
    'ada': r.ada,
    'keterangan': r.keterangan,
    'besselian': besselJson(r.besselian),
    'u1TD': r.u1TD,
    'u2TD': r.u2TD,
    'mxTD': r.mxTD,
    'u3TD': r.u3TD,
    'u4TD': r.u4TD,
    'u1UT': r.u1UT,
    'u2UT': r.u2UT,
    'mxUT': r.mxUT,
    'u3UT': r.u3UT,
    'u4UT': r.u4UT,
    'altU1': r.altU1,
    'altU2': r.altU2,
    'altMx': r.altMx,
    'altU3': r.altU3,
    'altU4': r.altU4,
    'azmU1': r.azmU1,
    'azmU2': r.azmU2,
    'azmMx': r.azmMx,
    'azmU3': r.azmU3,
    'azmU4': r.azmU4,
    'sunEphemeris': ephJson(r.sunEphemeris?.ra, r.sunEphemeris?.dec, r.sunEphemeris?.sd, r.sunEphemeris?.hp, r.sunEphemeris == null),
    'moonEphemeris': ephJson(r.moonEphemeris?.ra, r.moonEphemeris?.dec, r.moonEphemeris?.sd, r.moonEphemeris?.hp, r.moonEphemeris == null),
    'magnitude': r.magnitude,
    'obscuration': r.obscuration,
    'jenis': r.jenis,
    'durasiGerhana': r.durasiGerhana,
    'durasiTotalitas': r.durasiTotalitas,
  };
}

Map<String, Object?>? localSumJson(SolarEclipseLocalSummary? r) {
  if (r == null) return null;
  return {
    'tahunHijri': r.tahunHijri,
    'bulanHijri': r.bulanHijri,
    'u1TD': r.u1TD,
    'u2TD': r.u2TD,
    'mxTD': r.mxTD,
    'u3TD': r.u3TD,
    'u4TD': r.u4TD,
    'u1UT': r.u1UT,
    'u2UT': r.u2UT,
    'mxUT': r.mxUT,
    'u3UT': r.u3UT,
    'u4UT': r.u4UT,
    'altU1': r.altU1,
    'altU2': r.altU2,
    'altMx': r.altMx,
    'altU3': r.altU3,
    'altU4': r.altU4,
    'azmU1': r.azmU1,
    'azmU2': r.azmU2,
    'azmMx': r.azmMx,
    'azmU3': r.azmU3,
    'azmU4': r.azmU4,
    'magnitude': r.magnitude,
    'obscuration': r.obscuration,
    'durasiTotalitas': r.durasiTotalitas,
    'durasiGerhana': r.durasiGerhana,
    'sunEphemeris': ephJson(r.sunEphemeris?.ra, r.sunEphemeris?.dec, r.sunEphemeris?.sd, r.sunEphemeris?.hp, r.sunEphemeris == null),
    'moonEphemeris': ephJson(r.moonEphemeris?.ra, r.moonEphemeris?.dec, r.moonEphemeris?.sd, r.moonEphemeris?.hp, r.moonEphemeris == null),
    'besselian': besselJson(r.besselian),
    'jenis': r.jenis,
  };
}

void main(List<String> argv) {
  final s = SolarEclipseService();
  final cases = <Map<String, Object?>>[];

  // ── sBesselian & solarEclipseGlobal: semua bulan 1445–1450 H (+ beberapa bulan lain) ──
  for (var thn = 1445; thn <= 1450; thn++) {
    for (var bln = 1; bln <= 12; bln++) {
      cases.add(kase('sBesselian', [bln, thn], () => besselJson(s.sBesselian(bln, thn))));
      cases.add(kase('solarEclipseGlobal', [bln, thn], () => globalJson(s.solarEclipseGlobal(blnH: bln, thnH: thn))));
    }
  }

  // ── solarEclipseLocal: semua bulan 1445–1450 H di beberapa lokasi ──
  // [lon, lat, elev, pres, temp, tmZn]
  final locs = [
    [106.8, -6.2, 0.0, 1010.0, 10.0, 7.0], // Jakarta
    [-96.8, 32.78, 140.0, 1010.0, 20.0, -5.0], // Dallas (jalur total 8 Apr 2024)
    [-104.0, 25.3, 1200.0, 1013.25, 25.0, -6.0], // Nazas, Meksiko (jalur total 2024)
    [139.7, 35.7, 40.0, 1013.25, 15.0, 9.0], // Tokyo
    [10.75, 59.9, 0.0, 1013.25, 10.0, 1.0], // Oslo
  ];
  for (final l in locs) {
    for (var thn = 1445; thn <= 1450; thn++) {
      for (var bln = 1; bln <= 12; bln++) {
        cases.add(kase('solarEclipseLocal', [bln, thn, ...l], () => localJson(s.solarEclipseLocal(
              blnH: bln, thnH: thn, gLon: l[0], gLat: l[1], elev: l[2], pres: l[3], temp: l[4], tmZn: l[5]))));
      }
    }
  }

  // ── Range Hijriah: global & lokal, kedua TimeScale ──
  for (final ts in TimeScale.values) {
    cases.add(kase('solarEclipseGlobalRangeHijri', [1445, 1450, ts.name], () =>
        s.solarEclipseGlobalRangeHijri(tahunAwalH: 1445, tahunAkhirH: 1450, timeScale: ts).map(globalSumJson).toList()));
  }
  // Rentang lebih panjang (variasi jenis: hibrida, non-sentral) — cukup satu TimeScale.
  cases.add(kase('solarEclipseGlobalRangeHijri', [1420, 1444, 'jdTD'], () =>
      s.solarEclipseGlobalRangeHijri(tahunAwalH: 1420, tahunAkhirH: 1444, timeScale: TimeScale.jdTD).map(globalSumJson).toList()));
  for (final ts in TimeScale.values) {
    for (final l in locs.take(2)) {
      cases.add(kase('solarEclipseLocalRangeHijri', [1445, 1450, ...l, ts.name], () => s
          .solarEclipseLocalRangeHijri(
              tahunAwalH: 1445, tahunAkhirH: 1450, gLon: l[0], gLat: l[1], elev: l[2], pres: l[3], temp: l[4], tmZn: l[5], timeScale: ts)
          .map(localSumJson)
          .toList()));
    }
  }

  writeFixture(argv, 'solar', cases);
}
