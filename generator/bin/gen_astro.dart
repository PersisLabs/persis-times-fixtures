// Generator fixture paritas tumpukan presisi tinggi (VSOP87D + ELPMPP02):
// NutationAndObliquity, SunFunction, MoonLongitude/MoonLatitude/MoonDistance, MoonFunction.
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_astro.dart)
// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/core/astronomy/moon_distance.dart';
import 'package:persis_times/src/core/astronomy/moon_latitude.dart';
import 'package:persis_times/src/core/astronomy/moon_longitude.dart';
import 'package:persis_times/src/core/astronomy/nutation.dart';
import 'package:persis_times_parity/fixture.dart';

void main(List<String> argv) {
  final nt = NutationAndObliquity();
  final sn = SunFunction();
  final ml = MoonLongitude();
  final mb = MoonLatitude();
  final md = MoonDistance();
  final mn = MoonFunction();
  final cases = <Map<String, Object?>>[];

  // JD dari ~tahun 1000 s/d 2100.
  final jds = [
    2086308.0, // ~1000 M
    2268923.5, // ~1500 M
    2415020.0, // 1900
    2451545.0, // J2000
    2460409.25, // 8 Apr 2024 (gerhana Matahari)
    2461376.7, // 2 Des 2026
    2488069.5, // 2100
  ];
  final dts = [0.0, 69.184];
  // [lon, lat, elev]
  final locs = [
    [106.8, -6.2, 0.0],
    [106.8, -6.2, 1000.0],
    [10.75, 60.0, 0.0],
    [-70.5, -60.0, 1000.0],
  ];

  // ── NutationAndObliquity ─────────────────────────────────────
  for (final j in jds) {
    for (final d in dts) {
      cases.add(kase('nt.nutationInLongitude', [j, d], () => nt.nutationInLongitude(j, d)));
      cases.add(kase('nt.nutationInObliquity', [j, d], () => nt.nutationInObliquity(j, d)));
      cases.add(kase('nt.meanObliquityOfEcliptic', [j, d], () => nt.meanObliquityOfEcliptic(j, d)));
      cases.add(kase('nt.trueObliquityOfEcliptic', [j, d], () => nt.trueObliquityOfEcliptic(j, d)));
    }
  }

  // ── SunFunction ──────────────────────────────────────────────
  for (final j in jds) {
    for (final d in dts) {
      final a = [j, d];
      cases.add(kase('sn.earthHeliocentricLongitude', a, () => sn.earthHeliocentricLongitude(j, d)));
      cases.add(kase('sn.earthHeliocentricLatitude', a, () => sn.earthHeliocentricLatitude(j, d)));
      cases.add(kase('sn.earthRadiusVector', a, () => sn.earthRadiusVector(j, d)));
      for (final o in ['True', 'Appa', 'x']) {
        cases.add(kase('sn.sunGeocentricLongitude', [j, d, o], () => sn.sunGeocentricLongitude(j, d, o)));
      }
      cases.add(kase('sn.sunGeocentricLatitude', a, () => sn.sunGeocentricLatitude(j, d)));
      for (final o in ['AU', 'KM', 'ER', 'x']) {
        cases.add(kase('sn.sunGeocentricDistance', [j, d, o], () => sn.sunGeocentricDistance(j, d, o)));
      }
      cases.add(kase('sn.sunAberration', a, () => sn.sunAberration(j, d)));
      cases.add(kase('sn.sunGeocentricRightAscension', a, () => sn.sunGeocentricRightAscension(j, d)));
      cases.add(kase('sn.sunGeocentricDeclination', a, () => sn.sunGeocentricDeclination(j, d)));
      cases.add(kase('sn.greenwichApparentSiderialTime', a, () => sn.greenwichApparentSiderialTime(j, d)));
      cases.add(kase('sn.sunGeocentricGreenwichHourAngle', a, () => sn.sunGeocentricGreenwichHourAngle(j, d)));
      cases.add(kase('sn.sunGeocentricSemidiameter', a, () => sn.sunGeocentricSemidiameter(j, d)));
      cases.add(kase('sn.sunEquatorialHorizontalParallax', a, () => sn.sunEquatorialHorizontalParallax(j, d)));
      cases.add(kase('sn.equationOfTime', a, () => sn.equationOfTime(j, d)));
      for (final l in locs) {
        final lon = l[0], lat = l[1], el = l[2];
        final g = [j, d, lon, lat];
        final t = [j, d, lon, lat, el];
        cases.add(kase('sn.localApparentSiderialTime', [j, d, lon], () => sn.localApparentSiderialTime(j, d, lon)));
        cases.add(kase('sn.sunGeocentricLocalHourAngle', [j, d, lon], () => sn.sunGeocentricLocalHourAngle(j, d, lon)));
        cases.add(kase('sn.sunGeocentricAzimuth', g, () => sn.sunGeocentricAzimuth(j, d, lon, lat)));
        cases.add(kase('sn.sunGeocentricAltitude', g, () => sn.sunGeocentricAltitude(j, d, lon, lat)));
        cases.add(kase('sn.termN', t, () => sn.termN(j, d, lon, lat, el)));
        cases.add(kase('sn.parallaxInTheSunRightAscension', t, () => sn.parallaxInTheSunRightAscension(j, d, lon, lat, el)));
        cases.add(kase('sn.parallaxInTheSunAltitude', t, () => sn.parallaxInTheSunAltitude(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricLongitude', t, () => sn.sunTopocentricLongitude(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricLatitude', t, () => sn.sunTopocentricLatitude(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricRightAscension', t, () => sn.sunTopocentricRightAscension(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricDeclination', t, () => sn.sunTopocentricDeclination(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricGreenwichHourAngle', t, () => sn.sunTopocentricGreenwichHourAngle(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricLocalHourAngel', t, () => sn.sunTopocentricLocalHourAngel(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricAzimuth', t, () => sn.sunTopocentricAzimuth(j, d, lon, lat, el)));
        cases.add(kase('sn.sunTopocentricSemidiameter', t, () => sn.sunTopocentricSemidiameter(j, d, lon, lat, el)));
        for (final o in ['htu', 'htc', 'htl', 'htau', 'htac', 'htal', 'htou', 'htoc', 'htol', 'x']) {
          final pres = el > 0 ? 900.0 : 1010.0;
          final temp = el > 0 ? 18.0 : 28.0;
          cases.add(kase('sn.sunTopocentricAltitude', [...t, pres, temp, o],
              () => sn.sunTopocentricAltitude(j, d, lon, lat, el, pres, temp, o)));
        }
      }
    }
    cases.add(kase('sn.greenwichMeanSiderialTime', [j], () => sn.greenwichMeanSiderialTime(j)));
  }
  for (final lat in [-89.9, -60.0, -6.2, 0.0, 45.0, 60.0, 89.9]) {
    cases.add(kase('sn.termU', [lat], () => sn.termU(lat)));
    for (final el in [0.0, 1000.0]) {
      cases.add(kase('sn.termX', [lat, el], () => sn.termX(lat, el)));
      cases.add(kase('sn.termY', [lat, el], () => sn.termY(lat, el)));
    }
  }
  for (final h in [-2.0, -0.5, 0.0, 0.25, 5.0, 30.0, 89.0]) {
    for (final pt in [[1010.0, 10.0], [900.0, 30.0]]) {
      cases.add(kase('sn.atmosphericRefractionFromAirlessAltitude', [h, pt[0], pt[1]],
          () => sn.atmosphericRefractionFromAirlessAltitude(h, pt[0], pt[1])));
      cases.add(kase('mn.atmosphericRefractionFromApparentAltitude', [h, pt[0], pt[1]],
          () => mn.atmosphericRefractionFromApparentAltitude(h, pt[0], pt[1])));
    }
  }
  // [lat, lon, elev, tz]
  final ghurubLocs = [
    [-6.2, 106.8, 0.0, 7.0],
    [-6.2, 106.8, 1000.0, 7.0],
    [60.0, 10.75, 0.0, 1.0],
    [-60.0, -70.5, 1000.0, -4.0],
    [89.9, 0.0, 0.0, 0.0],
  ];
  for (final j in [2268923.5, 2451545.0, 2460409.25, 2461376.7, 2461556.3, 2488069.5]) {
    for (final g in ghurubLocs) {
      cases.add(kase('sn.jdGhurubSyams', [j, g[0], g[1], g[2], g[3]], () => sn.jdGhurubSyams(j, g[0], g[1], g[2], g[3])));
      cases.add(kase('sn.jdGhurubSyams2', [j, g[0], g[1], g[2], g[3]], () => sn.jdGhurubSyams2(j, g[0], g[1], g[2], g[3])));
    }
  }

  // ── MoonLongitude / MoonLatitude / MoonDistance ──────────────
  for (final j in jds) {
    for (final d in dts) {
      for (final o in ['L0', 'L1', 'L2', 'L3', 'L', 'True', 'Appa', 'x']) {
        cases.add(kase('ml.moonGeocentricLongitude', [j, d, o], () => ml.moonGeocentricLongitude(j, d, o)));
      }
      for (final o in ['Appa', 'True', 'x']) {
        cases.add(kase('mb.moonGeocentricLatitude', [j, d, o], () => mb.moonGeocentricLatitude(j, d, o)));
      }
      for (final o in ['R0', 'R1', 'R2', 'R3', 'Rp', 'R', 'KM', 'AU', 'ER', 'x']) {
        cases.add(kase('md.moonGeocentricDistance', [j, d, o], () => md.moonGeocentricDistance(j, d, o)));
      }
    }
  }

  // ── MoonFunction ─────────────────────────────────────────────
  for (final j in jds) {
    for (final d in dts) {
      final a = [j, d];
      cases.add(kase('mn.moonGeocentricRightAscension', a, () => mn.moonGeocentricRightAscension(j, d)));
      cases.add(kase('mn.moonGeocentricDeclination', a, () => mn.moonGeocentricDeclination(j, d)));
      cases.add(kase('mn.moonGeocentricGreenwichHourAngle', a, () => mn.moonGeocentricGreenwichHourAngle(j, d)));
      cases.add(kase('mn.moonEquatorialHorizontalParallax', a, () => mn.moonEquatorialHorizontalParallax(j, d)));
      cases.add(kase('mn.moonGeocentricSemidiameter', a, () => mn.moonGeocentricSemidiameter(j, d)));
      cases.add(kase('mn.moonSunGeocentricElongation', a, () => mn.moonSunGeocentricElongation(j, d)));
      cases.add(kase('mn.moonGeocentricPhaseAngle', a, () => mn.moonGeocentricPhaseAngle(j, d)));
      cases.add(kase('mn.moonGeocentricDiskIlluminatedFraction', a, () => mn.moonGeocentricDiskIlluminatedFraction(j, d)));
      cases.add(kase('mn.moonGeocentricBrightLimbAngle', a, () => mn.moonGeocentricBrightLimbAngle(j, d)));
      for (final l in locs) {
        final lon = l[0], lat = l[1], el = l[2];
        final g = [j, d, lon, lat];
        final t = [j, d, lon, lat, el];
        cases.add(kase('mn.moonGeocentricLocalHourAngel', [j, d, lon], () => mn.moonGeocentricLocalHourAngel(j, d, lon)));
        cases.add(kase('mn.moonGeocentricAzimuth', g, () => mn.moonGeocentricAzimuth(j, d, lon, lat)));
        cases.add(kase('mn.moonGeocentricAltitude', g, () => mn.moonGeocentricAltitude(j, d, lon, lat)));
        cases.add(kase('mn.termN', t, () => mn.termN(j, d, lon, lat, el)));
        cases.add(kase('mn.parallaxInTheMoonRightAscension', t, () => mn.parallaxInTheMoonRightAscension(j, d, lon, lat, el)));
        cases.add(kase('mn.parallaxInTheMoonAltitude', t, () => mn.parallaxInTheMoonAltitude(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricLongitude', t, () => mn.moonTopocentricLongitude(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricLatitude', t, () => mn.moonTopocentricLatitude(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricRightAscension', t, () => mn.moonTopocentricRightAscension(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricDeclination', t, () => mn.moonTopocentricDeclination(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricGreenwichHourAngle', t, () => mn.moonTopocentricGreenwichHourAngle(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricLocalHourAngel', t, () => mn.moonTopocentricLocalHourAngel(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricSemidiameter', t, () => mn.moonTopocentricSemidiameter(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricAzimuth', t, () => mn.moonTopocentricAzimuth(j, d, lon, lat, el)));
        cases.add(kase('mn.moonSunTopocentricElongation', t, () => mn.moonSunTopocentricElongation(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricPhaseAngle', t, () => mn.moonTopocentricPhaseAngle(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricDiskIlluminatedFraction', t, () => mn.moonTopocentricDiskIlluminatedFraction(j, d, lon, lat, el)));
        cases.add(kase('mn.moonTopocentricBrightLimbAngle', t, () => mn.moonTopocentricBrightLimbAngle(j, d, lon, lat, el)));
        for (final o in ['htu', 'htc', 'htl', 'htau', 'htac', 'htal', 'htou', 'htoc', 'htol', 'Rhtc', 'Rhtu', 'Rhtl', 'Dip', 'x']) {
          final pres = el > 0 ? 900.0 : 1010.0;
          final temp = el > 0 ? 18.0 : 28.0;
          cases.add(kase('mn.moonTopocentricAltitude', [...t, pres, temp, o],
              () => mn.moonTopocentricAltitude(j, d, lon, lat, el, pres, temp, o)));
        }
      }
    }
  }

  // Fase Bulan, gerhana, ijtimak (bulan Hijriah).
  final hijri = [
    [1, 400], [9, 900], [6, 1320], [9, 1445], [10, 1445], [8, 1447], [9, 1447], [12, 1447], [3, 1450], [7, 1520],
  ];
  for (final h in hijri) {
    for (final k in [0, 1, 2, 3, 4, 5]) {
      cases.add(kase('mn.moonPhasesModified', [h[0], h[1], k], () => mn.moonPhasesModified(h[0], h[1], k)));
    }
    for (final k in [1, 2, 3]) {
      cases.add(kase('mn.jdeEclipseModified', [h[0], h[1], k], () => mn.jdeEclipseModified(h[0], h[1], k)));
    }
  }
  // Cakupan cabang gerhana (|sin F| > 0,36 → 0.0) di rentang bulan berurutan.
  for (var m = 1; m <= 12; m++) {
    for (final y in [1446, 1447]) {
      for (final k in [1, 2]) {
        cases.add(kase('mn.jdeEclipseModified', [m, y, k], () => mn.jdeEclipseModified(m, y, k)));
      }
    }
  }
  final hijriConj = [
    [9, 900], [9, 1445], [10, 1445], [9, 1447], [10, 1447], [12, 1520],
  ];
  for (final h in hijriConj) {
    for (final d in [0.0, 69.184]) {
      for (final o in ['Ijtima', 'Bujur', 'x']) {
        cases.add(kase('mn.geocentricConjunction', [h[0], h[1], d, o], () => mn.geocentricConjunction(h[0], h[1], d, o)));
      }
      for (final l in [locs[0], locs[2], locs[3]]) {
        for (final o in ['Ijtima', 'Bujur']) {
          cases.add(kase('mn.topocentricConjunction', [h[0], h[1], d, l[0], l[1], l[2], o],
              () => mn.topocentricConjunction(h[0], h[1], d, l[0], l[1], l[2], o)));
        }
      }
    }
  }

  // Terbit/transit/terbenam Bulan: [tgl, bln, thn]
  final dates = [
    [15, 6, 1500], [1, 1, 2000], [8, 4, 2024], [2, 12, 2026], [17, 3, 2026], [31, 12, 2100],
  ];
  // [lon, lat, elev, tz]
  final rsLocs = [
    [106.8, -6.2, 0.0, 7.0],
    [106.8, -6.2, 1000.0, 7.0],
    [10.75, 60.0, 0.0, 1.0],
    [-70.5, -60.0, 1000.0, -4.0],
  ];
  for (final dd in dates) {
    for (final l in rsLocs) {
      for (final ty in ['TRANSIT', 'RISE', 'SET']) {
        for (final it in [1, 3]) {
          cases.add(kase('mn.moonTransitRiseSet', [dd[0], dd[1], dd[2], l[0], l[1], l[2], l[3], ty, it],
              () => mn.moonTransitRiseSet(dd[0], dd[1], dd[2], l[0], l[1], l[2], l[3], ty, it)));
        }
      }
    }
  }

  writeFixture(argv, 'astro', cases);
}
