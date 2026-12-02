// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/core/astronomy/nutation_meeus.dart';
import 'package:persis_times_parity/fixture.dart';

/// Fixture paritas untuk tumpukan algoritma Meeus:
/// NutationCalculator, SunCalculator, MoonCalculator.
void main(List<String> argv) {
  final nt = NutationCalculator();
  final sn = SunCalculator();
  final mn = MoonCalculator();
  final cases = <Map<String, Object?>>[];

  // JD dari ~tahun 1000 s/d 2100.
  final jds = [
    2086302.5, // ~1000
    2268923.25, // ~1500
    2299160.5, // 1582-10-15
    2415020.0, // 1900
    2451545.0, // J2000
    2460000.25, // 2023
    2461376.7, // 2026-12
    2488069.5, // 2100
  ];
  // [lon, lat, elev]
  final locs = [
    [106.8, -6.2, 0.0], // Jakarta
    [106.8, -6.2, 1000.0], // Jakarta, 1000 m
    [-0.13, 60.0, 0.0], // lintang tinggi utara
    [151.2, -60.0, 1000.0], // lintang tinggi selatan
  ];
  final deltaTs = [0.0, 69.2];

  // ── NutationCalculator ──────────────────────────────────────────
  for (final j in [...jds, 0.0, 1000000.5, 2816787.5]) {
    cases.add(kase('nt.nutationInLongitude', [j], () => nt.nutationInLongitude(j)));
    cases.add(kase('nt.nutationInObliquity', [j], () => nt.nutationInObliquity(j)));
    cases.add(kase('nt.meanObliquityOfEcliptic', [j], () => nt.meanObliquityOfEcliptic(j)));
    cases.add(kase('nt.obliquityOfEcliptic', [j], () => nt.obliquityOfEcliptic(j)));
  }

  // ── SunCalculator: geosentris ────────────────────────────────────
  for (final j in jds) {
    cases.add(kase('sn.earthHeliocentricLongitude', [j], () => sn.earthHeliocentricLongitude(j)));
    cases.add(kase('sn.earthHeliocentricLatitude', [j], () => sn.earthHeliocentricLatitude(j)));
    cases.add(kase('sn.earthRadiusVector', [j], () => sn.earthRadiusVector(j)));
    cases.add(kase('sn.greenwichMeanSiderialTime', [j], () => sn.greenwichMeanSiderialTime(j)));
    for (final o in ['', 'AU', 'km', ' E R', 'x']) {
      cases.add(kase('sn.sunGeocentricDistance', [j, o], () => sn.sunGeocentricDistance(j, optResult: o)));
    }
    for (final d in deltaTs) {
      for (final o in ['True', 'Appa', '']) {
        cases.add(kase('sn.sunGeocentricLongitude', [j, d, o], () => sn.sunGeocentricLongitude(j, d, o)));
        cases.add(kase('sn.sunGeocentricLatitude', [j, d, o], () => sn.sunGeocentricLatitude(j, d, o)));
      }
      cases.add(kase('sn.sunGeocentricRightAscension', [j, d], () => sn.sunGeocentricRightAscension(j, d)));
      cases.add(kase('sn.sunGeocentricDeclination', [j, d], () => sn.sunGeocentricDeclination(j, d)));
      cases.add(kase('sn.greenwichApparentSiderialTime', [j, d], () => sn.greenwichApparentSiderialTime(j, d)));
      cases.add(kase('sn.sunGeocentricGreenwichHourAngle', [j, d], () => sn.sunGeocentricGreenwichHourAngle(j, d)));
      cases.add(kase('sn.sunGeocentricSemidiameter', [j, d], () => sn.sunGeocentricSemidiameter(j, d)));
      cases.add(kase('sn.sunEquatorialHorizontalParallax', [j, d], () => sn.sunEquatorialHorizontalParallax(j, d)));
      cases.add(kase('sn.equationOfTime', [j, d], () => sn.equationOfTime(j, d)));
    }
  }
  for (final lat in [-60.0, -6.2, 0.0, 21.4, 60.0, 89.0]) {
    cases.add(kase('sn.termU', [lat], () => sn.termU(lat)));
    for (final e in [0.0, 1000.0]) {
      cases.add(kase('sn.termX', [lat, e], () => sn.termX(lat, e)));
      cases.add(kase('sn.termY', [lat, e], () => sn.termY(lat, e)));
    }
  }
  for (final h in [-1.5, -0.5, 0.0, 0.25, 5.0, 45.0, 89.5]) {
    for (final pt in [
      [1010.0, 10.0],
      [1000.0, 27.0],
    ]) {
      cases.add(kase('sn.atmosphericRefractionFromAirlessAltitude', [h, pt[0], pt[1]],
          () => sn.atmosphericRefractionFromAirlessAltitude(h, pt[0], pt[1])));
      cases.add(kase('mn.atmosphericRefractionFromApparentAltitude', [h, pt[0], pt[1]],
          () => mn.atmosphericRefractionFromApparentAltitude(h, pt[0], pt[1])));
    }
  }

  // ── SunCalculator & MoonCalculator: topocentris ─────────────────
  const sunAltOpts = ['htu', 'htc', 'htl', 'htau', 'htac', 'htal', 'htou', 'htoc', 'htol', 'x'];
  const moonAltOpts = [
    'htu', 'htc', 'htl', 'htau', 'htac', 'htal', 'htou', 'htoc', 'htol', 'Rhtc', 'Rhtu', 'Rhtl', 'Dip', 'x',
  ];
  for (final j in jds) {
    for (var li = 0; li < locs.length; li++) {
      final l = locs[li];
      final lon = l[0], lat = l[1], el = l[2];
      final d = li.isEven ? 0.0 : 69.2;
      final a5 = [j, d, lon, lat, el];

      cases.add(kase('sn.localApparentSiderialTime', [j, d, lon], () => sn.localApparentSiderialTime(j, d, lon)));
      cases.add(kase('sn.sunGeocentricLocalHourAngle', [j, d, lon], () => sn.sunGeocentricLocalHourAngle(j, d, lon)));
      cases.add(kase('sn.sunGeocentricAzimuth', [j, d, lon, lat], () => sn.sunGeocentricAzimuth(j, d, lon, lat)));
      cases.add(kase('sn.sunGeocentricAltitude', [j, d, lon, lat], () => sn.sunGeocentricAltitude(j, d, lon, lat)));
      cases.add(kase('sn.termN', a5, () => sn.termN(j, d, lon, lat, el)));
      cases.add(kase('sn.parallaxInTheSunRightAscension', a5, () => sn.parallaxInTheSunRightAscension(j, d, lon, lat, el)));
      cases.add(kase('sn.parallaxInTheSunAltitude', a5, () => sn.parallaxInTheSunAltitude(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricLongitude', a5, () => sn.sunTopocentricLongitude(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricLatitude', a5, () => sn.sunTopocentricLatitude(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricRightAscension', a5, () => sn.sunTopocentricRightAscension(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricDeclination', a5, () => sn.sunTopocentricDeclination(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricGreenwichHourAngle', a5, () => sn.sunTopocentricGreenwichHourAngle(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricLocalHourAngel', a5, () => sn.sunTopocentricLocalHourAngel(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricAzimuth', a5, () => sn.sunTopocentricAzimuth(j, d, lon, lat, el)));
      cases.add(kase('sn.sunTopocentricSemidiameter', a5, () => sn.sunTopocentricSemidiameter(j, d, lon, lat, el)));

      cases.add(kase('mn.moonGeocentricLocalHourAngel', [j, d, lon], () => mn.moonGeocentricLocalHourAngel(j, d, lon)));
      cases.add(kase('mn.moonGeocentricAzimuth', [j, d, lon, lat], () => mn.moonGeocentricAzimuth(j, d, lon, lat)));
      cases.add(kase('mn.moonGeocentricAltitude', [j, d, lon, lat], () => mn.moonGeocentricAltitude(j, d, lon, lat)));
      cases.add(kase('mn.termN', a5, () => mn.termN(j, d, lon, lat, el)));
      cases.add(kase('mn.parallaxInTheMoonRightAscension', a5, () => mn.parallaxInTheMoonRightAscension(j, d, lon, lat, el)));
      cases.add(kase('mn.parallaxInTheMoonAltitude', a5, () => mn.parallaxInTheMoonAltitude(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricLongitude', a5, () => mn.moonTopocentricLongitude(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricLatitude', a5, () => mn.moonTopocentricLatitude(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricRightAscension', a5, () => mn.moonTopocentricRightAscension(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricDeclination', a5, () => mn.moonTopocentricDeclination(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricGreenwichHourAngle', a5, () => mn.moonTopocentricGreenwichHourAngle(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricLocalHourAngel', a5, () => mn.moonTopocentricLocalHourAngel(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricSemidiameter', a5, () => mn.moonTopocentricSemidiameter(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricAzimuth', a5, () => mn.moonTopocentricAzimuth(j, d, lon, lat, el)));
      cases.add(kase('mn.moonSunTopocentricElongation', a5, () => mn.moonSunTopocentricElongation(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricPhaseAngle', a5, () => mn.moonTopocentricPhaseAngle(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricDiskIlluminatedFraction', a5,
          () => mn.moonTopocentricDiskIlluminatedFraction(j, d, lon, lat, el)));
      cases.add(kase('mn.moonTopocentricBrightLimbAngle', a5, () => mn.moonTopocentricBrightLimbAngle(j, d, lon, lat, el)));

      final pt = li < 2 ? [1010.0, 10.0] : [1000.0, 27.0];
      for (final o in sunAltOpts) {
        cases.add(kase('sn.sunTopocentricAltitude', [...a5, pt[0], pt[1], o],
            () => sn.sunTopocentricAltitude(j, d, lon, lat, el, pt[0], pt[1], o)));
      }
      for (final o in moonAltOpts) {
        cases.add(kase('mn.moonTopocentricAltitude', [...a5, pt[0], pt[1], o],
            () => mn.moonTopocentricAltitude(j, d, lon, lat, el, pt[0], pt[1], o)));
      }
    }
  }

  // ── MoonCalculator: geosentris ──────────────────────────────────
  for (final j in [...jds, 2460000.75, 2460015.5]) {
    for (final o in ['', 'True', 'Appa', 'x']) {
      cases.add(kase('mn.moonGeocentricLongitude', [j, 0.0, o], () => mn.moonGeocentricLongitude(j, 0.0, o)));
      cases.add(kase('mn.moonGeocentricLatitude', [j, 0.0, o], () => mn.moonGeocentricLatitude(j, 0.0, o)));
    }
    for (final o in ['', 'AU', 'km', ' E R', 'x']) {
      cases.add(kase('mn.moonGeocentricDistance', [j, o], () => mn.moonGeocentricDistance(j, optResult: o)));
    }
    for (final d in deltaTs) {
      cases.add(kase('mn.moonGeocentricRightAscension', [j, d], () => mn.moonGeocentricRightAscension(j, d)));
      cases.add(kase('mn.moonGeocentricDeclination', [j, d], () => mn.moonGeocentricDeclination(j, d)));
      cases.add(kase('mn.moonGeocentricGreenwichHourAngle', [j, d], () => mn.moonGeocentricGreenwichHourAngle(j, d)));
      cases.add(kase('mn.moonEquatorialHorizontalParallax', [j, d], () => mn.moonEquatorialHorizontalParallax(j, d)));
      cases.add(kase('mn.moonGeocentricSemidiameter', [j, d], () => mn.moonGeocentricSemidiameter(j, d)));
      cases.add(kase('mn.moonSunGeocentricElongation', [j, d], () => mn.moonSunGeocentricElongation(j, d)));
      cases.add(kase('mn.moonGeocentricPhaseAngle', [j, d], () => mn.moonGeocentricPhaseAngle(j, d)));
      cases.add(kase('mn.moonGeocentricDiskIlluminatedFraction', [j, d],
          () => mn.moonGeocentricDiskIlluminatedFraction(j, d)));
      cases.add(kase('mn.moonGeocentricBrightLimbAngle', [j, d], () => mn.moonGeocentricBrightLimbAngle(j, d)));
    }
    for (final k in [0, 1, 2, 3, 4, 5]) {
      cases.add(kase('mn.moonPhasesModifiedJD', [j, k], () => mn.moonPhasesModifiedJD(j, k)));
    }
  }

  // ── MoonCalculator: fase, gerhana, ijtimak ──────────────────────
  for (final y in [391, 900, 1300, 1445, 1447, 1525]) {
    for (var m = 1; m <= 12; m++) {
      for (final k in [0, 1, 2, 3, 4]) {
        cases.add(kase('mn.moonPhasesModified', [m, y, k], () => mn.moonPhasesModified(m, y, k)));
      }
      for (final k in [0, 1, 2]) {
        cases.add(kase('mn.jdeEclipseModified', [m, y, k], () => mn.jdeEclipseModified(m, y, k)));
      }
    }
  }
  for (final y in [900, 1445, 1447, 1525]) {
    for (final m in [1, 6, 9, 10, 12]) {
      for (final o in ['Ijtima', 'Bujur', '']) {
        cases.add(kase('mn.geocentricConjunction', [m, y, 69.2, o], () => mn.geocentricConjunction(m, y, 69.2, o)));
      }
      for (final l in locs) {
        for (final o in ['Ijtima', 'Bujur']) {
          cases.add(kase('mn.topocentricConjunction', [m, y, 0.0, l[0], l[1], l[2], o],
              () => mn.topocentricConjunction(m, y, 0.0, l[0], l[1], l[2], o)));
        }
      }
    }
  }

  // ── Terbit/transit/terbenam Bulan & ghurub Matahari ─────────────
  final dates = [
    [15, 3, 1000],
    [1, 1, 1900],
    [1, 1, 2000],
    [20, 3, 2025],
    [2, 12, 2026],
    [17, 2, 2026],
    [31, 12, 2100],
  ];
  final tzs = [7.0, 0.0, 10.0, 0.0];
  for (final dt in dates) {
    for (var li = 0; li < locs.length; li++) {
      final l = locs[li];
      final tz = tzs[li];
      for (final ty in ['TRANSIT', 'RISE', 'SET']) {
        for (final it in [1, 3]) {
          cases.add(kase('mn.moonTransitRiseSet', [dt[0], dt[1], dt[2], l[0], l[1], l[2], tz, ty, it],
              () => mn.moonTransitRiseSet(dt[0], dt[1], dt[2], l[0], l[1], l[2], tz, ty, it)));
        }
      }
    }
  }
  for (final j in [...jds, 2460753.5, 2461088.2]) {
    for (var li = 0; li < locs.length; li++) {
      final l = locs[li];
      for (final tz in [tzs[li], -5.0]) {
        cases.add(kase('sn.jdGhurubSyams', [j, l[1], l[0], l[2], tz], () => sn.jdGhurubSyams(j, l[1], l[0], l[2], tz)));
        cases.add(kase('sn.jdGhurubSyams2', [j, l[1], l[0], l[2], tz], () => sn.jdGhurubSyams2(j, l[1], l[0], l[2], tz)));
      }
    }
  }

  // Lintang kutub (matahari tidak terbenam/terbit) → cabang jdGS = 0.0.
  for (final j in [2461212.5, 2461395.5]) {
    for (final lat in [68.0, -68.0, 80.0]) {
      cases.add(kase('sn.jdGhurubSyams', [j, lat, 25.0, 0.0, 2.0], () => sn.jdGhurubSyams(j, lat, 25.0, 0.0, 2.0)));
      cases.add(kase('sn.jdGhurubSyams2', [j, lat, 25.0, 0.0, 2.0], () => sn.jdGhurubSyams2(j, lat, 25.0, 0.0, 2.0)));
      cases.add(kase('mn.moonTransitRiseSet', [21, 6, 2026, 25.0, lat, 0.0, 2.0, 'RISE', 3],
          () => mn.moonTransitRiseSet(21, 6, 2026, 25.0, lat, 0.0, 2.0, 'RISE', 3)));
    }
  }

  writeFixture(argv, 'meeus', cases);
}
