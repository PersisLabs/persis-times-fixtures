// Generator fixture paritas kiblat & hisab awal bulan:
// ArahKiblat, QiblaService, HisabAwalBulanService, PetaVisibilitasService.
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_hisab.dart)
// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/core/qibla/arah_kiblat.dart';
import 'package:persis_times/src/model/awal_bulan/hilal_data.dart';
import 'package:persis_times/src/model/moon/moon_data_geo.dart';
import 'package:persis_times/src/model/moon/moon_data_topo.dart';
import 'package:persis_times/src/model/qibla/qibla_event_result.dart';
import 'package:persis_times/src/model/qibla/qibla_moon_yearly_result.dart';
import 'package:persis_times/src/model/qibla/qibla_result.dart';
import 'package:persis_times/src/model/sun/sun_data_geo.dart';
import 'package:persis_times/src/model/sun/sun_data_topo.dart';
import 'package:persis_times_parity/fixture.dart';

// ── Serialisasi model (eksplisit; model Dart tidak punya toJson) ──
Map<String, Object?> sEvt(QiblaEventResult e) =>
    {'jd': e.jd, 'jamDes': e.jamDes, 'tinggi': e.tinggi, 'deklinasi': e.deklinasi};

Map<String, Object?> sQibla(QiblaResult r) => {
      'arahSpherical': r.arahSpherical,
      'arahEllipsoid': r.arahEllipsoid,
      'arahVincenty': r.arahVincenty,
      'jarakSphericalKm': r.jarakSphericalKm,
      'jarakEllipsoidKm': r.jarakEllipsoidKm,
      'jarakVincentyKm': r.jarakVincentyKm,
      'bayangan1': r.bayangan1,
      'bayangan2': r.bayangan2,
      'rashdul1': sEvt(r.rashdul1),
      'rashdul2': sEvt(r.rashdul2),
      'antipoda1': sEvt(r.antipoda1),
      'antipoda2': sEvt(r.antipoda2),
    };

Map<String, Object?> sMoonYearly(QiblaMoonYearlyResult r) => {
      'data': r.data.map((y) => {'tahun': y.tahun, 'events': y.events.map(sEvt).toList()}).toList(),
    };

Object? sRangeMap(Map<String, dynamic> m) =>
    m.map((k, v) => MapEntry(k, v is QiblaEventResult ? sEvt(v) : v));

Map<String, Object?> sSunGeo(SunDataGeo s) => {
      'longitudeTrue': s.longitudeTrue,
      'longitudeApparent': s.longitudeApparent,
      'latitudeTrue': s.latitudeTrue,
      'latitudeApparent': s.latitudeApparent,
      'rightAscension': s.rightAscension,
      'declination': s.declination,
      'greenwichApparentSiderealTime': s.greenwichApparentSiderealTime,
      'localApparentSiderealTime': s.localApparentSiderealTime,
      'greenwichHourAngle': s.greenwichHourAngle,
      'localHourAngle': s.localHourAngle,
      'azimuth': s.azimuth,
      'altitude': s.altitude,
      'distanceAU': s.distanceAU,
      'distanceKm': s.distanceKm,
      'distanceER': s.distanceER,
      'semidiameter': s.semidiameter,
      'horizontalParallax': s.horizontalParallax,
    };

Map<String, Object?> sSunTopo(SunDataTopo s) => {
      'longitudeApparent': s.longitudeApparent,
      'latitudeApparent': s.latitudeApparent,
      'rightAscension': s.rightAscension,
      'declination': s.declination,
      'azimuth': s.azimuth,
      'altitudeAirlessUpper': s.altitudeAirlessUpper,
      'altitudeAirlessCenter': s.altitudeAirlessCenter,
      'altitudeAirlessLower': s.altitudeAirlessLower,
      'altitudeApparentUpper': s.altitudeApparentUpper,
      'altitudeApparentCenter': s.altitudeApparentCenter,
      'altitudeApparentLower': s.altitudeApparentLower,
      'altitudeObserveredUpper': s.altitudeObserveredUpper,
      'altitudeObserveredCenter': s.altitudeObserveredCenter,
      'altitudeObserveredLower': s.altitudeObserveredLower,
      'semidiameter': s.semidiameter,
      'greenwichHourAngle': s.greenwichHourAngle,
      'localHourAngle': s.localHourAngle,
    };

Map<String, Object?> sMoonGeo(MoonDataGeo m) => {
      'longitudeTrue': m.longitudeTrue,
      'longitudeApparent': m.longitudeApparent,
      'latitudeTrue': m.latitudeTrue,
      'latitudeApparent': m.latitudeApparent,
      'rightAscension': m.rightAscension,
      'declination': m.declination,
      'distanceAU': m.distanceAU,
      'distanceKm': m.distanceKm,
      'distanceER': m.distanceER,
      'greenwichHourAngle': m.greenwichHourAngle,
      'localHourAngle': m.localHourAngle,
      'horizontalParallax': m.horizontalParallax,
      'semidiameter': m.semidiameter,
      'azimuth': m.azimuth,
      'altitude': m.altitude,
      'phaseAngle': m.phaseAngle,
      'diskIlluminationFraction': m.diskIlluminationFraction,
      'brightLimbAngle': m.brightLimbAngle,
    };

Map<String, Object?> sMoonTopo(MoonDataTopo m) => {
      'longitudeApparent': m.longitudeApparent,
      'latitudeApparent': m.latitudeApparent,
      'rightAscension': m.rightAscension,
      'declination': m.declination,
      'greenwichHourAngle': m.greenwichHourAngle,
      'localHourAngle': m.localHourAngle,
      'horizontalParallax': m.horizontalParallax,
      'semidiameter': m.semidiameter,
      'azimuth': m.azimuth,
      'altitudeAirlessUpper': m.altitudeAirlessUpper,
      'altitudeAirlessCenter': m.altitudeAirlessCenter,
      'altitudeAirlessLower': m.altitudeAirlessLower,
      'altitudeApparentUpper': m.altitudeApparentUpper,
      'altitudeApparentCenter': m.altitudeApparentCenter,
      'altitudeApparentLower': m.altitudeApparentLower,
      'altitudeObservedUpper': m.altitudeObservedUpper,
      'altitudeObservedCenter': m.altitudeObservedCenter,
      'altitudeObservedLower': m.altitudeObservedLower,
      'phaseAngle': m.phaseAngle,
      'diskIlluminationFraction': m.diskIlluminationFraction,
      'brightLimbAngle': m.brightLimbAngle,
    };

Map<String, Object?> sHilal(HilalData h) => {
      'elongationGeo': h.elongationGeo,
      'elongationTopo': h.elongationTopo,
      'crescentWidthGeo': h.crescentWidthGeo,
      'crescentWidthTopo': h.crescentWidthTopo,
      'relativeAltitudeGeo': h.relativeAltitudeGeo,
      'relativeAltitudeTopo': h.relativeAltitudeTopo,
      'qOdeh': h.qOdeh,
      'bestTime': h.bestTime,
      'imkanMabimsStatus': h.imkanMabimsStatus,
      'imkanTurkiStatus': h.imkanTurkiStatus,
      'wujudHilalStatus': h.wujudHilalStatus,
    };

Map<String, Object?> sHisab(HisabAwalBulanResult r) => {
      'jd': r.jd,
      'deltaT': r.deltaT,
      'geojdIjtimak': r.geojdIjtimak,
      'topojdIjtimak': r.topojdIjtimak,
      'sunsetJD': r.sunsetJD,
      'moonsetJD': r.moonsetJD,
      'imkanMabimsStatus': r.imkanMabimsStatus,
      'imkanTurkiStatus': r.imkanTurkiStatus,
      'wujudHilalStatus': r.wujudHilalStatus,
      'sunGeo': sSunGeo(r.sunGeo),
      'sunTopo': sSunTopo(r.sunTopo),
      'moonGeo': sMoonGeo(r.moonGeo),
      'moonTopo': sMoonTopo(r.moonTopo),
      'hilal': sHilal(r.hilal),
    };

Map<String, Object?> sPeta(PetaVisibilitasHilalResult r) => {
      'geojdIjtimak': r.geojdIjtimak,
      'sunsetJD': r.sunsetJD,
      'elongGeo': r.elongGeo,
      'elongasi': r.elongasi,
      'arcv': r.arcv,
      'daz': r.daz,
      'crescentWidth': r.crescentWidth,
      'moonAltitude': r.moonAltitude,
      'moonTopoAltitudeObsCenter': r.moonTopoAltitudeObsCenter,
      'moonGeoAltitude': r.moonGeoAltitude,
      'moonLowerLimbAltitude': r.moonLowerLimbAltitude,
      'qOdeh': r.qOdeh,
      'zonaOdeh': r.zonaOdeh,
      'wPrime': r.wPrime,
      'qYallop': r.qYallop,
      'zonaYallop': r.zonaYallop,
      'dalt1': r.dalt1,
      'dalt2': r.dalt2,
      'saaoStatus': r.saaoStatus,
      'maunderMinimum': r.maunderMinimum,
      'maunderVisible': r.maunderVisible,
      'bruinMinimum': r.bruinMinimum,
      'bruinVisible': r.bruinVisible,
      'mabimsVisible': r.mabimsVisible,
      'mabimsStatus': r.mabimsStatus,
      'turkiVisible': r.turkiVisible,
      'turkiStatus': r.turkiStatus,
    };

void main(List<String> argv) {
  final ak = ArahKiblat();
  final qs = QiblaService();
  final hs = HisabAwalBulanService();
  final pv = PetaVisibilitasService();
  final cases = <Map<String, Object?>>[];

  // [lon, lat, tz]
  final cities = <String, List<double>>{
    'Jakarta': [106.8456, -6.2088, 7.0],
    'London': [-0.1276, 51.5072, 0.0],
    'NewYork': [-74.006, 40.7128, -5.0],
    'Tokyo': [139.6917, 35.6895, 9.0],
    'Sydney': [151.2093, -33.8688, 10.0],
    'Madinah': [39.6142, 24.4672, 3.0],
    'DekatMakkah': [39.85, 21.40, 3.0],
    'Kabah': [39.0 + 49.0 / 60.0 + 34.27 / 3600.0, 21.0 + 25.0 / 60.0 + 21.02 / 3600.0, 3.0],
    'Antipoda': [-140.1738, -21.4225, -9.0],
    'DekatAntipoda': [-140.0, -21.0, -9.0],
    'CapeTown': [18.4241, -33.9249, 2.0],
    'Kutub': [0.0, 89.9, 0.0],
    'Ekuator': [-60.0, 0.0, -4.0],
  };

  // ── ArahKiblat: arah & jarak ─────────────────────────────────
  for (final c in cities.values) {
    final lon = c[0], lat = c[1];
    cases.add(kase('ak.arahQiblatSpherical', [lon, lat], () => ak.arahQiblatSpherical(lon, lat)));
    cases.add(kase('ak.arahQiblaWithEllipsoidCorrection', [lon, lat], () => ak.arahQiblaWithEllipsoidCorrection(lon, lat)));
    for (final o in ['PtoQ', 'QtoP', 'Dist', 'x']) {
      cases.add(kase('ak.arahQiblaVincenty', [lon, lat, o], () => ak.arahQiblaVincenty(lon, lat, o)));
    }
    cases.add(kase('ak.jarakQiblatSpherical', [lon, lat], () => ak.jarakQiblatSpherical(lon, lat)));
    cases.add(kase('ak.jarakQiblatEllipsoid', [lon, lat], () => ak.jarakQiblatEllipsoid(lon, lat)));
  }

  // ── Bayangan kiblat harian ───────────────────────────────────
  final dates = [
    [1, 1, 2024], [28, 5, 2024], [15, 7, 2025], [21, 6, 2026], [2, 12, 2026], [22, 12, 2030], [1, 3, 1990],
  ];
  for (final c in cities.values) {
    for (final d in dates) {
      for (final az in ['spherical', 'Ellipsoid', 'vincenty']) {
        for (final opt in [1, 2, 3]) {
          final a = [c[0], c[1], d[0], d[1], d[2], c[2], az, opt];
          cases.add(kase('ak.bayanganQiblatHarian', a,
              () => ak.bayanganQiblatHarian(c[0], c[1], d[0], d[1], d[2], c[2], az, opt)));
        }
      }
    }
  }

  // ── Rashdul kiblat Matahari & antipoda ───────────────────────
  for (final y in [1990, 2024, 2025, 2026, 2100]) {
    for (final tz in [7.0, 0.0]) {
      for (final opt in [1, 2, 3]) {
        cases.add(kase('ak.rashdulQiblat', [y, tz, opt], () => sEvt(ak.rashdulQiblat(y, tz, opt))));
        cases.add(kase('ak.antipodaKabah', [y, tz, opt], () => sEvt(ak.antipodaKabah(y, tz, opt))));
      }
    }
  }

  // ── Rashdul kiblat Bulan ─────────────────────────────────────
  for (final y in [2024, 2026]) {
    cases.add(kase('ak.rashdulQiblatBulan', [y, 7.0], () => ak.rashdulQiblatBulan(y, 7.0).map(sEvt).toList()));
  }

  // ── QiblaService ─────────────────────────────────────────────
  for (final e in cities.entries.take(6)) {
    final c = e.value;
    for (final az in ['spherical', 'ellipsoid', 'vincenty']) {
      final p = {'tglM': 2, 'blnM': 12, 'thnM': 2026, 'gLon': c[0], 'gLat': c[1], 'tmZn': c[2], 'azQiblat': az};
      cases.add(kase('qs.getQibla', [p], () => sQibla(qs.getQibla(
          tglM: 2, blnM: 12, thnM: 2026, gLon: c[0], gLat: c[1], tmZn: c[2], azQiblat: az))));
    }
  }
  {
    final c = cities['Jakarta']!;
    final p = {'tglM': 28, 'blnM': 5, 'thnM': 2024, 'gLon': c[0], 'gLat': c[1], 'tmZn': c[2]};
    cases.add(kase('qs.getQibla', [p], () => sQibla(qs.getQibla(
        tglM: 28, blnM: 5, thnM: 2024, gLon: c[0], gLat: c[1], tmZn: c[2]))));
  }
  for (final e in [cities['Jakarta']!, cities['London']!, cities['Sydney']!]) {
    for (final az in ['spherical', 'vincenty']) {
      final p = {
        'tglAwal': 25, 'blnAwal': 12, 'thnAwal': 2025, 'tglAkhir': 6, 'blnAkhir': 1, 'thnAkhir': 2026,
        'gLon': e[0], 'gLat': e[1], 'tmZn': e[2], 'azQiblat': az,
      };
      cases.add(kase('qs.getQiblaRange', [p], () => qs.getQiblaRange(
          tglAwal: 25, blnAwal: 12, thnAwal: 2025, tglAkhir: 6, blnAkhir: 1, thnAkhir: 2026,
          gLon: e[0], gLat: e[1], tmZn: e[2], azQiblat: az)));
    }
  }
  for (final tz in [7.0, 3.0]) {
    final p = {'tahunAwal': 2025, 'tahunAkhir': 2027, 'tmZn': tz};
    cases.add(kase('qs.getRashdulRange', [p],
        () => qs.getRashdulRange(tahunAwal: 2025, tahunAkhir: 2027, tmZn: tz).map(sRangeMap).toList()));
    cases.add(kase('qs.getAntipodaRange', [p],
        () => qs.getAntipodaRange(tahunAwal: 2025, tahunAkhir: 2027, tmZn: tz).map(sRangeMap).toList()));
  }
  {
    final p = {'tahunAwal': 2025, 'tahunAkhir': 2025, 'tmZn': 7.0};
    cases.add(kase('qs.getRashdulBulanRange', [p],
        () => sMoonYearly(qs.getRashdulBulanRange(tahunAwal: 2025, tahunAkhir: 2025, tmZn: 7.0))));
  }

  // ── HisabAwalBulanService ────────────────────────────────────
  // [lon, lat, tz, elev, pres, temp]
  final hLocs = [
    [106.8456, -6.2088, 7.0, 0.0, 1010.0, 28.0], // Jakarta
    [95.3238, 5.5483, 7.0, 25.0, 1010.0, 27.0], // Banda Aceh
    [39.8262, 21.4225, 3.0, 277.0, 1000.0, 30.0], // Makkah
    [-0.1276, 51.5072, 0.0, 1000.0, 900.0, 10.0], // London (elevasi tinggi)
  ];
  for (final bln in [9, 10, 12]) {
    for (var thn = 1445; thn <= 1450; thn++) {
      for (final l in hLocs) {
        for (final tbh in [0, 1]) {
          final p = {
            'blnH': bln, 'thnH': thn, 'gLon': l[0], 'gLat': l[1], 'tmZn': l[2], 'elev': l[3],
            'pres': l[4], 'temp': l[5], 'tbhHari': tbh, 'optKriteria': tbh + 1,
          };
          cases.add(kase('hs.hitung', [p], () => sHisab(hs.hitung(
              blnH: bln, thnH: thn, gLon: l[0], gLat: l[1], tmZn: l[2], elev: l[3],
              pres: l[4], temp: l[5], tbhHari: tbh, optKriteria: tbh + 1))));
        }
      }
    }
  }

  // ── PetaVisibilitasService (grid kecil) ──────────────────────
  final petaMonths = [[9, 1445], [10, 1446], [12, 1447], [9, 1450]];
  for (final m in petaMonths) {
    cases.add(kase('pv.preHitung', [{'blnH': m[0], 'thnH': m[1]}], () {
      final r = pv.preHitung(blnH: m[0], thnH: m[1]);
      return {'jdIjtimak': r.jdIjtimak, 'deltaT': r.deltaT};
    }));
    final pre = pv.preHitung(blnH: m[0], thnH: m[1]);
    for (var lat = -60.0; lat <= 60.0; lat += 30.0) {
      for (var lon = -180.0; lon < 180.0; lon += 45.0) {
        for (final tbh in [0, 1]) {
          final p = {
            'blnH': m[0], 'thnH': m[1], 'gLon': lon, 'gLat': lat, 'tmZn': 0.0, 'tbhHari': tbh,
            'jdIjtimak': pre.jdIjtimak, 'deltaT': pre.deltaT,
          };
          cases.add(kase('pv.hitung', [p], () => sPeta(pv.hitung(
              blnH: m[0], thnH: m[1], gLon: lon, gLat: lat, tmZn: 0.0, tbhHari: tbh,
              jdIjtimak: pre.jdIjtimak, deltaT: pre.deltaT))));
        }
      }
    }
  }
  // Tanpa jdIjtimak/deltaT (hitung sendiri), dan hanya salah satu diisi.
  for (final l in [[106.8456, -6.2088, 7.0], [39.8262, 21.4225, 3.0], [-74.006, 40.7128, -5.0]]) {
    for (final m in petaMonths) {
      final p = {'blnH': m[0], 'thnH': m[1], 'gLon': l[0], 'gLat': l[1], 'tmZn': l[2], 'tbhHari': 0};
      cases.add(kase('pv.hitung', [p], () => sPeta(pv.hitung(
          blnH: m[0], thnH: m[1], gLon: l[0], gLat: l[1], tmZn: l[2], tbhHari: 0))));
    }
    final p2 = {'blnH': 9, 'thnH': 1447, 'gLon': l[0], 'gLat': l[1], 'tmZn': l[2], 'tbhHari': 1, 'jdIjtimak': 2461000.0};
    cases.add(kase('pv.hitung', [p2], () => sPeta(pv.hitung(
        blnH: 9, thnH: 1447, gLon: l[0], gLat: l[1], tmZn: l[2], tbhHari: 1, jdIjtimak: 2461000.0))));
  }

  writeFixture(argv, 'hisab', cases);
}
