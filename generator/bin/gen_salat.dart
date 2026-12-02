// Generator fixture paritas waktu salat, kalender Hijriah, ephemeris Matahari & Bulan:
// PrayerMethod, WaktuSalat, SalatService, CalendarService, SunService, MoonService.
// Jalankan dari root repo: ./generate.sh (atau: cd generator && dart run bin/gen_salat.dart)
// ignore_for_file: implementation_imports
import 'package:persis_times/persis_times.dart';
import 'package:persis_times/src/core/prayer/waktu_salat.dart';
import 'package:persis_times/src/model/moon/moon_result.dart';
import 'package:persis_times/src/model/salat/salat_daily_result.dart';
import 'package:persis_times/src/model/sun/sun_result.dart';
import 'package:persis_times_parity/fixture.dart';

// ── Serialisasi eksplisit (model Dart tidak punya toJson) ─────────────────
Map<String, Object?> pmJson(PrayerMethod? p) => p == null
    ? {'null': true}
    : {
        'name': p.name,
        'hmSubuh': p.hmSubuh,
        'hmIsya': p.hmIsya,
        'isCustom': p.isCustom,
        'isyaMenitSetelahMagrib': p.isyaMenitSetelahMagrib,
        'isyaMenitSetelahMagribRamadan': p.isyaMenitSetelahMagribRamadan,
        'isyaBerbasisInterval': p.isyaBerbasisInterval,
      };

Map<String, Object?> svJson(SalatValue v) => {
      'time': v.time,
      'status': v.status.name,
      'label': v.status.label,
      'isNormal': v.isNormal,
    };

Map<String, Object?> dailyJson(SalatDailyResult r) => {
      'subuh': svJson(r.subuh),
      'syuruk': svJson(r.syuruk),
      'duha': svJson(r.duha),
      'zuhur': svJson(r.zuhur),
      'asar': svJson(r.asar),
      'magrib': svJson(r.magrib),
      'isya': svJson(r.isya),
      'nisfuLail': svJson(r.nisfuLail),
    };

Map<String, Object?> sunJson(SunResult r) => {
      'jd': r.jd,
      'deltaT': r.deltaT,
      'geoLongitudeTrue': r.geoLongitudeTrue,
      'geoLongitudeApparent': r.geoLongitudeApparent,
      'geoLatitudeTrue': r.geoLatitudeTrue,
      'geoLatitudeApparent': r.geoLatitudeApparent,
      'geoDistanceKm': r.geoDistanceKm,
      'geoDistanceAu': r.geoDistanceAu,
      'geoDistanceEr': r.geoDistanceEr,
      'geoRightAscensionApparent': r.geoRightAscensionApparent,
      'geoDeclinationApparent': r.geoDeclinationApparent,
      'geoGreenwichHourAngleApparent': r.geoGreenwichHourAngleApparent,
      'geoLocalHourAngleApparent': r.geoLocalHourAngleApparent,
      'geoAzimuthApparent': r.geoAzimuthApparent,
      'geoAltitudeApparent': r.geoAltitudeApparent,
      'geoHorizontalParallax': r.geoHorizontalParallax,
      'geoSemidiameter': r.geoSemidiameter,
      'equationOfTime': r.equationOfTime,
      'topoLongitudeApparent': r.topoLongitudeApparent,
      'topoLatitudeApparent': r.topoLatitudeApparent,
      'topoRightAscensionApparent': r.topoRightAscensionApparent,
      'topoDeclinationApparent': r.topoDeclinationApparent,
      'topoGreenwichHourAngleApparent': r.topoGreenwichHourAngleApparent,
      'topoLocalHourAngleApparent': r.topoLocalHourAngleApparent,
      'topoSemidiameterApparent': r.topoSemidiameterApparent,
      'topoAzimuthApparent': r.topoAzimuthApparent,
      'topoAltitudeUpperAirless': r.topoAltitudeUpperAirless,
      'topoAltitudeCenterAirless': r.topoAltitudeCenterAirless,
      'topoAltitudeLowerAirless': r.topoAltitudeLowerAirless,
      'topoAltitudeUpperApparent': r.topoAltitudeUpperApparent,
      'topoAltitudeCenterApparent': r.topoAltitudeCenterApparent,
      'topoAltitudeLowerApparent': r.topoAltitudeLowerApparent,
      'topoAltitudeUpperObserved': r.topoAltitudeUpperObserved,
      'topoAltitudeCenterObserved': r.topoAltitudeCenterObserved,
      'topoAltitudeLowerObserved': r.topoAltitudeLowerObserved,
    };

Map<String, Object?> moonJson(MoonResult r) => {
      'jd': r.jd,
      'deltaT': r.deltaT,
      'geoLongitudeTrue': r.geoLongitudeTrue,
      'geoLongitudeApparent': r.geoLongitudeApparent,
      'geoLatitudeTrue': r.geoLatitudeTrue,
      'geoLatitudeApparent': r.geoLatitudeApparent,
      'geoDistanceKm': r.geoDistanceKm,
      'geoDistanceAu': r.geoDistanceAu,
      'geoDistanceEr': r.geoDistanceEr,
      'geoRightAscensionApparent': r.geoRightAscensionApparent,
      'geoDeclinationApparent': r.geoDeclinationApparent,
      'geoGreenwichHourAngleApparent': r.geoGreenwichHourAngleApparent,
      'geoLocalHourAngleApparent': r.geoLocalHourAngleApparent,
      'geoAzimuthApparent': r.geoAzimuthApparent,
      'geoAltitudeApparent': r.geoAltitudeApparent,
      'geoHorizontalParallax': r.geoHorizontalParallax,
      'geoSemidiameter': r.geoSemidiameter,
      'geoPhaseAngle': r.geoPhaseAngle,
      'geoIlluminatedFraction': r.geoIlluminatedFraction,
      'geoBrightLimbAngle': r.geoBrightLimbAngle,
      'geoSunElongation': r.geoSunElongation,
      'topoLongitudeApparent': r.topoLongitudeApparent,
      'topoLatitudeApparent': r.topoLatitudeApparent,
      'topoRightAscensionApparent': r.topoRightAscensionApparent,
      'topoDeclinationApparent': r.topoDeclinationApparent,
      'topoGreenwichHourAngleApparent': r.topoGreenwichHourAngleApparent,
      'topoLocalHourAngleApparent': r.topoLocalHourAngleApparent,
      'topoSemidiameterApparent': r.topoSemidiameterApparent,
      'topoPhaseAngleApparent': r.topoPhaseAngleApparent,
      'topoIlluminatedFractionApparent': r.topoIlluminatedFractionApparent,
      'topoBrightLimbAngleApparent': r.topoBrightLimbAngleApparent,
      'topoAzimuthApparent': r.topoAzimuthApparent,
      'topoAltitudeUpperAirless': r.topoAltitudeUpperAirless,
      'topoAltitudeCenterAirless': r.topoAltitudeCenterAirless,
      'topoAltitudeLowerAirless': r.topoAltitudeLowerAirless,
      'topoAltitudeUpperApparent': r.topoAltitudeUpperApparent,
      'topoAltitudeCenterApparent': r.topoAltitudeCenterApparent,
      'topoAltitudeLowerApparent': r.topoAltitudeLowerApparent,
      'topoAltitudeUpperObserved': r.topoAltitudeUpperObserved,
      'topoAltitudeCenterObserved': r.topoAltitudeCenterObserved,
      'topoAltitudeLowerObserved': r.topoAltitudeLowerObserved,
      'topoSunElongationApparent': r.topoSunElongationApparent,
      'jdMoonRise': r.jdMoonRise,
      'jdMoonTransit': r.jdMoonTransit,
      'jdMoonSet': r.jdMoonSet,
    };

/// Spesifikasi metode di argumen fixture: nama (predefined) atau {"custom": [nama, hmSubuh, hmIsya]}.
Object pmSpec(PrayerMethod p) => p.isCustom ? {'custom': [p.name, p.hmSubuh, p.hmIsya]} : p.name;

class Loc {
  final String name;
  final double lon, lat, elev, tz;
  const Loc(this.name, this.lon, this.lat, this.elev, this.tz);
}

void main(List<String> argv) {
  final ws = WaktuSalat();
  final svc = SalatService();
  final cal = CalendarService();
  final sun = SunService();
  final moon = MoonService();
  final cases = <Map<String, Object?>>[];

  const locs = [
    Loc('Jakarta', 106.8, -6.2, 10.0, 7.0),
    Loc('Makkah', 39.8262, 21.4225, 277.0, 3.0),
    Loc('Oslo60', 10.75, 60.0, 0.0, 1.0),
    Loc('Lat65', 25.47, 65.0, 0.0, 2.0),
    Loc('Tromso', 18.96, 69.65, 0.0, 1.0),
    Loc('Selatan60', -70.5, -60.0, 50.0, -4.0),
    Loc('Bandung', 107.6, -6.9, 768.0, 7.0),
    Loc('Kutub85', 10.0, 85.0, 0.0, 1.0), // malam kutub → status dark
  ];
  // [tgl, bln, thn]
  const dates = [
    [15, 7, 1990],
    [1, 1, 2024],
    [11, 3, 2024], // awal Ramadan 1445
    [21, 6, 2024],
    [1, 3, 2025], // awal Ramadan 1446
    [21, 12, 2025],
    [18, 2, 2026], // sekitar awal Ramadan 1447
    [2, 12, 2026],
    [8, 2, 2027], // sekitar awal Ramadan 1448
    [23, 9, 2027],
    [20, 3, 2050],
  ];

  // ── PrayerMethod ────────────────────────────────────────────
  cases.add(kase('pm.predefined', [], () => PrayerMethod.predefined.map(pmJson).toList()));
  for (final n in [
    'Persatuan Islam',
    'kemenag ri',
    'UMMUL QURA',
    'Muslim World League',
    'University of Islamic Science, Karachi',
    'tidak ada',
    '',
  ]) {
    cases.add(kase('pm.fromName', [n], () => pmJson(PrayerMethod.fromName(n))));
  }
  cases.add(kase('pm.custom', ['Kustom', -19.0, -17.0], () => pmJson(PrayerMethod.custom('Kustom', -19.0, -17.0))));

  // ── WaktuSalat ──────────────────────────────────────────────
  for (final d in dates) {
    final tg = d[0], bl = d[1], th = d[2];
    for (final l in locs) {
      cases.add(kase('ws.zuhur', [tg, bl, th, l.lon, l.tz], () => svJson(ws.zuhur(tg, bl, th, l.lon, l.tz))));
      cases.add(kase('ws.asar', [tg, bl, th, l.lon, l.lat, l.tz], () => svJson(ws.asar(tg, bl, th, l.lon, l.lat, l.tz))));
      final e = [tg, bl, th, l.lon, l.lat, l.elev, l.tz];
      cases.add(kase('ws.magrib', e, () => svJson(ws.magrib(tg, bl, th, l.lon, l.lat, l.elev, l.tz))));
      cases.add(kase('ws.syuruk', e, () => svJson(ws.syuruk(tg, bl, th, l.lon, l.lat, l.elev, l.tz))));
      cases.add(kase('ws.duha', e, () => svJson(ws.duha(tg, bl, th, l.lon, l.lat, l.elev, l.tz))));
      for (final hm in [null, -15.0, -18.0, -20.0]) {
        final a = [tg, bl, th, l.lon, l.lat, l.tz, hm];
        cases.add(kase('ws.isya', a, () => svJson(ws.isya(tg, bl, th, l.lon, l.lat, l.tz, hm))));
        cases.add(kase('ws.subuh', a, () => svJson(ws.subuh(tg, bl, th, l.lon, l.lat, l.tz, hm))));
      }
      for (final p in [PrayerMethod.kemenagRI, PrayerMethod.muhammadiyah, PrayerMethod.egyptianGeneralAuthority]) {
        cases.add(kase('ws.nisfuLail', [...e, pmSpec(p)],
            () => svJson(ws.nisfuLail(tg, bl, th, l.lon, l.lat, l.elev, l.tz, prayerMethod: p))));
      }
    }
  }
  for (final j in [4.5, 4.999, 12.0, 11.9999, 17.98333, 18.75, 23.99, 0.0]) {
    for (final i in [0, 1, 2, 3, -1, 61]) {
      cases.add(kase('ws.ihtiyathShalat', [j, i], () => ws.ihtiyathShalat(j, i)));
    }
  }

  // ── SalatService.waktuSalatHarian ───────────────────────────
  final methods = [...PrayerMethod.predefined, PrayerMethod.custom('Kustom', -19.0, -16.0)];
  final harianDates = [
    [1, 1, 2024],
    [11, 3, 2024],
    [1, 3, 2025],
    [18, 2, 2026],
    [2, 12, 2026],
    [8, 2, 2027],
  ];
  for (final d in harianDates) {
    for (final l in locs) {
      for (final p in methods) {
        // Ummul Qura + isRamadan otomatis memanggil kalender MABIMS: batasi ke beberapa lokasi.
        final isUQ = p.isyaBerbasisInterval;
        final ramOpts = isUQ ? [null, true, false] : [null];
        for (final ram in ramOpts) {
          if (isUQ && ram == null && !(l.name == 'Makkah' || l.name == 'Jakarta' || l.name == 'Tromso')) continue;
          final opts = {
            'tglM': d[0], 'blnM': d[1], 'thnM': d[2],
            'gLon': l.lon, 'gLat': l.lat, 'elev': l.elev, 'tmZn': l.tz,
            'prayerMethod': pmSpec(p),
            'isRamadan': ram,
          };
          cases.add(kase('svc.waktuSalatHarian', [opts], () => dailyJson(svc.waktuSalatHarian(
                tglM: d[0], blnM: d[1], thnM: d[2],
                gLon: l.lon, gLat: l.lat, elev: l.elev, tmZn: l.tz,
                prayerMethod: p, isRamadan: ram,
              ))));
        }
      }
    }
  }
  // Variasi ihtiyath (termasuk ihtyDuha/ihtyNisfu yang diabaikan Dart).
  for (final l in [locs[0], locs[1], locs[3]]) {
    for (final p in [PrayerMethod.kemenagRI, PrayerMethod.ummulQura]) {
      for (final iht in [
        [2, 2, 2, 2, 2, 2, 2, 2],
        [1, -2, 5, 3, 4, 1, 0, 7],
        [59, 0, 0, 0, 0, 0, 61, 0],
      ]) {
        final opts = {
          'tglM': 12, 'blnM': 3, 'thnM': 2024,
          'gLon': l.lon, 'gLat': l.lat, 'elev': l.elev, 'tmZn': l.tz,
          'prayerMethod': pmSpec(p),
          'ihtySubuh': iht[0], 'ihtySyuruk': iht[1], 'ihtyDuha': iht[2], 'ihtyZuhur': iht[3],
          'ihtyAsar': iht[4], 'ihtyMagrib': iht[5], 'ihtyIsya': iht[6], 'ihtyNisfu': iht[7],
        };
        cases.add(kase('svc.waktuSalatHarian', [opts], () => dailyJson(svc.waktuSalatHarian(
              tglM: 12, blnM: 3, thnM: 2024,
              gLon: l.lon, gLat: l.lat, elev: l.elev, tmZn: l.tz,
              prayerMethod: p,
              ihtySubuh: iht[0], ihtySyuruk: iht[1], ihtyDuha: iht[2], ihtyZuhur: iht[3],
              ihtyAsar: iht[4], ihtyMagrib: iht[5], ihtyIsya: iht[6], ihtyNisfu: iht[7],
            ))));
      }
    }
  }

  // ── SalatService.getSalatRange ──────────────────────────────
  // [tglAwal, blnAwal, thnAwal, tglAkhir, blnAkhir, thnAkhir, locIdx, method, ihty]
  final ranges = <List<Object?>>[
    [25, 2, 2025, 5, 3, 2025, 0, PrayerMethod.kemenagRI, 2],
    [14, 2, 2026, 22, 2, 2026, 1, PrayerMethod.ummulQura, null],
    [5, 3, 2024, 14, 3, 2024, 0, PrayerMethod.ummulQura, 1],
    [18, 6, 2025, 24, 6, 2025, 3, PrayerMethod.muslimWorldLeague, null],
    [18, 6, 2025, 22, 6, 2025, 4, PrayerMethod.persatuanIslam, 0],
    [29, 12, 2026, 3, 1, 2027, 2, PrayerMethod.muhammadiyah, 3],
    [27, 2, 2028, 2, 3, 2028, 6, PrayerMethod.nahdlatulUlama, 2], // tahun kabisat
    [5, 3, 2026, 1, 3, 2026, 0, PrayerMethod.kemenagRI, null], // rentang terbalik → kosong
  ];
  for (final r in ranges) {
    final l = locs[r[6] as int];
    final p = r[7] as PrayerMethod;
    final iht = r[8] as int?;
    final opts = {
      'tglAwal': r[0], 'blnAwal': r[1], 'thnAwal': r[2],
      'tglAkhir': r[3], 'blnAkhir': r[4], 'thnAkhir': r[5],
      'gLon': l.lon, 'gLat': l.lat, 'elev': l.elev, 'tmZn': l.tz,
      'prayerMethod': pmSpec(p),
      'ihtySubuh': iht, 'ihtySyuruk': iht, 'ihtyDuha': iht, 'ihtyZuhur': iht,
      'ihtyAsar': iht, 'ihtyMagrib': iht, 'ihtyIsya': iht, 'ihtyNisfu': iht,
    };
    cases.add(kase('svc.getSalatRange', [opts], () => svc.getSalatRange(
          tglAwal: r[0] as int, blnAwal: r[1] as int, thnAwal: r[2] as int,
          tglAkhir: r[3] as int, blnAkhir: r[4] as int, thnAkhir: r[5] as int,
          gLon: l.lon, gLat: l.lat, elev: l.elev, tmZn: l.tz,
          prayerMethod: p,
          ihtySubuh: iht, ihtySyuruk: iht, ihtyDuha: iht, ihtyZuhur: iht,
          ihtyAsar: iht, ihtyMagrib: iht, ihtyIsya: iht, ihtyNisfu: iht,
        )));
  }

  // ── CalendarService: Hijriah → Masehi (JD awal bulan) ───────
  final abqYears = <List<int>>[];
  for (var y = 1444; y <= 1450; y++) {
    for (var m = 1; m <= 12; m++) {
      abqYears.add([m, y]);
    }
  }
  for (final y in [1300, 1350, 1400, 1420, 1500, 1550]) {
    for (final m in [1, 9, 10, 12]) {
      abqYears.add([m, y]);
    }
  }
  for (final h in abqYears) {
    final m = h[0], y = h[1];
    cases.add(kase('cal.abqMabims', [m, y], () => cal.abqMabims(m, y)));
    cases.add(kase('cal.abqWujudulHilal', [m, y], () => cal.abqWujudulHilal(m, y)));
    cases.add(kase('cal.abqUmmulQura', [m, y], () => cal.abqUmmulQura(m, y)));
    cases.add(kase('cal.abqTurki', [m, y], () => cal.abqTurki(m, y)));
  }
  cases.add(kase('cal.namaBulanHijriah', [], () => cal.namaBulanHijriah));

  // ── CalendarService: Masehi → Hijriah ───────────────────────
  final calDates = <List<int>>[];
  // Setiap ~53 hari dari 2020 s/d 2030.
  var cursor = DateTime.utc(2020, 1, 3);
  while (cursor.isBefore(DateTime.utc(2031, 1, 1))) {
    calDates.add([cursor.day, cursor.month, cursor.year]);
    cursor = cursor.add(const Duration(days: 53));
  }
  // Batas-batas Ramadan/Syawal/Zulhijjah 2024–2027.
  calDates.addAll([
    [10, 3, 2024], [11, 3, 2024], [12, 3, 2024], [9, 4, 2024], [10, 4, 2024],
    [28, 2, 2025], [1, 3, 2025], [2, 3, 2025], [30, 3, 2025], [31, 3, 2025],
    [17, 2, 2026], [18, 2, 2026], [19, 2, 2026], [19, 3, 2026], [20, 3, 2026], [27, 5, 2026],
    [7, 2, 2027], [8, 2, 2027], [9, 2, 2027], [9, 3, 2027], [10, 3, 2027],
  ]);
  // Rentang luas.
  calDates.addAll([
    [1, 1, 1900], [17, 8, 1945], [1, 1, 1970], [29, 2, 2000], [31, 12, 2049], [15, 6, 2077], [1, 1, 2100],
  ]);
  for (final d in calDates) {
    final tg = d[0], bl = d[1], th = d[2];
    cases.add(kase('cal.serviceKalenderHijriahMABIMS', d, () => cal.serviceKalenderHijriahMABIMS(tg, bl, th)));
    cases.add(kase('cal.serviceKalenderHijriahWH', d, () => cal.serviceKalenderHijriahWH(tg, bl, th)));
    cases.add(kase('cal.serviceKalenderHijriahUQ', d, () => cal.serviceKalenderHijriahUQ(tg, bl, th)));
    cases.add(kase('cal.serviceKalenderHijriahTURKI', d, () => cal.serviceKalenderHijriahTURKI(tg, bl, th)));
  }

  // ── SunService & MoonService ────────────────────────────────
  // [tgl, bln, thn, jam, menit, detik]
  const times = [
    [8, 4, 2024, 18, 20, 0],
    [29, 3, 2025, 17, 45, 30],
    [2, 12, 2026, 5, 0, 0],
    [17, 2, 2026, 18, 15, 0],
    [1, 1, 2000, 12, 0, 0],
    [21, 6, 2025, 23, 59, 59],
  ];
  for (final t in times) {
    for (final l in [locs[0], locs[1], locs[3], locs[4], locs[5]]) {
      for (final dto in [null, 69.0]) {
        // Tekanan/suhu menurut ketinggian.
        final pres = l.elev > 100 ? 950.0 : 1010.0;
        final temp = l.lat.abs() > 50 ? 5.0 : 28.0;
        final opts = {
          'tglM': t[0], 'blnM': t[1], 'thnM': t[2], 'jam': t[3], 'menit': t[4], 'detik': t[5],
          'gLon': l.lon, 'gLat': l.lat, 'elev': l.elev, 'tmZn': l.tz,
          'temp': temp, 'pres': pres, 'deltaTOverride': dto,
        };
        cases.add(kase('sun.calculate', [opts], () => sunJson(sun.calculate(
              tglM: t[0], blnM: t[1], thnM: t[2], jam: t[3], menit: t[4], detik: t[5],
              gLon: l.lon, gLat: l.lat, elev: l.elev, tmZn: l.tz,
              temp: temp, pres: pres, deltaTOverride: dto,
            ))));
        if (dto == null || l.name == 'Jakarta') {
          cases.add(kase('moon.calculate', [opts], () => moonJson(moon.calculate(
                tglM: t[0], blnM: t[1], thnM: t[2], jam: t[3], menit: t[4], detik: t[5],
                gLon: l.lon, gLat: l.lat, elev: l.elev, tmZn: l.tz,
                temp: temp, pres: pres, deltaTOverride: dto,
              ))));
        }
      }
    }
  }

  writeFixture(argv, 'salat', cases);
}
