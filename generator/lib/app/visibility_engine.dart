// SALINAN VERBATIM dari aplikasi PERSIS TIMES: lib/pages/almanak_page/services/visibility_engine.dart
// (+ pembungkus publik untuk uji paritas di bagian akhir). Jangan diubah selain bagian akhir.
// ignore_for_file: unnecessary_brace_in_string_interps
// ═══════════════════════════════════════════════════════════════════
// VISIBILITY ENGINE v18 (fix: zona terputus / sisi poligon miring)
//
// Kriteria: Odeh, Yallop, Maunder, SAAO, Bruin,
//           IR MABIMS, IR Turki/KHGT
// + Garis ketinggian 0-5 derajat
// + Kurva merah (moonAltMari<0 OR ijtimak topo setelah sunset)
//
// PERBAIKAN v18:
//  1. _bisect: nilai "belum ijtimak" (-inf) di titik tengah dulu membuat
//     SELURUH baris lintang dibuang (return null). Sekarang -inf dianggap
//     "tidak visibel" dan bisection diteruskan.
//  2. Baris lintang tanpa batas zona dulu DILEWATI sehingga spline/poligon
//     menarik garis lurus (chord) melintasi celah -> tepi miring panjang.
//     Sekarang setiap baris selalu punya batas: hijau kosong = -180,
//     merah kosong = +180.
//  3. Hasil spline Catmull-Rom di-clamp ke [-180, 180] (overshoot).
// ═══════════════════════════════════════════════════════════════════

import 'dart:isolate';
import 'dart:math' as math;
import 'package:persis_times/persis_times.dart';

const List<double> kOdehThresholds = [5.65, 2.00, -0.96];
// Yallop 4 zona: A>0.216, B>-0.014, C>-0.160, D>-0.232
// Zona E (<-0.232) dan F (<-0.293) tidak dirender
const List<double> kYallopThresholds = [0.216, -0.014, -0.160, -0.232];
const List<double> kAltitudeLines = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0];

// ───────────────────────────────────────────────────────────────────
// PARAMETER
// ───────────────────────────────────────────────────────────────────
class VisibilityComputeParams {
  final int blnH, thnH, tbhHari;
  final double latStep;
  final String method;
  final double subuhAngle; // sudut tinggi matahari saat fajar/subuh (negatif)
  final String akurasi;

  const VisibilityComputeParams(
      {required this.blnH,
      required this.thnH,
      required this.tbhHari,
      this.latStep = 3.0,
      this.method = 'Odeh',
      this.subuhAngle = -18.0,
      this.akurasi = "Akurasi Sedang" //Default
      });

  Map<String, dynamic> toMap() => {
        'blnH': blnH,
        'thnH': thnH,
        'tbhHari': tbhHari,
        'latStep': latStep,
        'method': method,
        'subuhAngle': subuhAngle,
        'akurasi': akurasi,
      };

  factory VisibilityComputeParams.fromMap(Map<String, dynamic> m) =>
      VisibilityComputeParams(
        blnH: m['blnH'] as int,
        thnH: m['thnH'] as int,
        tbhHari: m['tbhHari'] as int,
        latStep: (m['latStep'] as num).toDouble(),
        method: m['method'] as String? ?? 'Odeh',
        subuhAngle: (m['subuhAngle'] as num?)?.toDouble() ?? -18.0,
        akurasi: m['akurasi'] as String? ?? 'Akurasi Sedang',
      );
}

// ───────────────────────────────────────────────────────────────────
// SUNSET — 2 iterasi Meeus
// ───────────────────────────────────────────────────────────────────
({double jdSunset, double dltT})? _calcSunset(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  double lon,
  dynamic sn,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double jSS = 0.0, dltT = 0.0, cosHaS = 0.0;
  for (int itr = 0; itr < 2; itr++) {
    final jd = jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0);
    dltT = dt.deltaT(jd);
    final decS = sn.sunGeocentricDeclination(jd, dltT);
    final sdS = sn.sunGeocentricSemidiameter(jd, dltT);
    final eot = sn.equationOfTime(jd, dltT);
    final altS = -(sdS + 34.16 / 60.0 - 0.0024);
    cosHaS = (math.sin(mf.rad(altS)) -
            math.sin(mf.rad(lat)) * math.sin(mf.rad(decS))) /
        (math.cos(mf.rad(lat)) * math.cos(mf.rad(decS)));
    if (cosHaS.abs() < 1) {
      jSS = mf.deg(math.acos(cosHaS)) / 15.0 + 12.0 - eot - lon / 15.0;
    }
  }
  if (cosHaS.abs() >= 1) return null;
  return (jdSunset: jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0), dltT: dltT);
}

// ───────────────────────────────────────────────────────────────────
// SEMUA NILAI ASTRONOMIS SAAT SUNSET
// ───────────────────────────────────────────────────────────────────
({
  double moonAltTopo,
  double moonAltMari,
  double moonAltGeo,
  double sunAltTopo,
  double arcv,
  double arcvGeo,
  double daz,
  double eloGeo,
  double w,
  double wYallop,
})? _sunsetValues(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  double lon,
  double jdIjtGeo,
  dynamic sn,
  dynamic mo,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  final s = _calcSunset(tglM, blnM, thnM, lat, lon, sn, dt, mf, jdCalc);
  if (s == null || s.jdSunset < jdIjtGeo) return null;

  final jd = s.jdSunset;
  final dT = s.dltT;

  // Toposentris
  final moonAltTopo =
      mo.moonTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, "htc");
  final moonAltMari =
      mo.moonTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, "htoc");
  final sunAltTopo =
      sn.sunTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, "htc");

  // Geosentris
  final moonAltGeo = mo.moonGeocentricAltitude(jd, dT, lon, lat);
  final sunAltGeo = sn.sunGeocentricAltitude(jd, dT, lon, lat);

  // ARCV Odeh: toposentris
  final arcv = moonAltTopo + sunAltTopo.abs();

  // ARCV Yallop: geosentris
  final arcvGeo = moonAltGeo - sunAltGeo;

  final moonAz = mo.moonTopocentricAzimuth(jd, dT, lon, lat, 0.0);
  final sunAz = sn.sunTopocentricAzimuth(jd, dT, lon, lat, 0.0);
  final daz = (moonAz - sunAz).abs();

  // Elongasi geosentris (ARCL di Yallop)
  final eloGeo = mo.moonSunGeocentricElongation(jd, dT);

  // W Odeh: SD_topo × (1 - cos ARCL_topo) × 60
  final eT = mo.moonSunTopocentricElongation(jd, dT, lon, lat, 0.0);
  final sd = mo.moonTopocentricSemidiameter(jd, dT, lon, lat, 0.0);
  final w = sd * (1.0 - math.cos(mf.rad(eT))) * 60.0;

  // W' Yallop: SD_topo × (1 - cos ARCL_geo) × 60
  final wYallop = sd * (1.0 - math.cos(mf.rad(eloGeo))) * 60.0;

  return (
    moonAltTopo: moonAltTopo,
    moonAltMari: moonAltMari,
    moonAltGeo: moonAltGeo,
    sunAltTopo: sunAltTopo,
    arcv: arcv,
    arcvGeo: arcvGeo,
    daz: daz,
    eloGeo: eloGeo,
    w: w,
    wYallop: wYallop,
  );
}

// ───────────────────────────────────────────────────────────────────
// RUMUS KRITERIA
// ───────────────────────────────────────────────────────────────────
double _qOdeh(double arcv, double w) =>
    arcv -
    (-0.1018 * math.pow(w, 3) + 0.7319 * math.pow(w, 2) - 6.3226 * w + 7.1651);

double _qYallop(double arcvGeo, double wYallop) =>
    (arcvGeo -
        (11.8371 -
            6.3226 * wYallop +
            0.7319 * math.pow(wYallop, 2) -
            0.1018 * math.pow(wYallop, 3))) /
    10.0;

double _maunder(double arcv, double daz) =>
    arcv - (11.0 - daz / 9.0 - daz * daz / 100.0);

double _bruin(double arcv, double w) =>
    arcv -
    (12.4023 - 9.4878 * w + 3.9512 * math.pow(w, 2) - 0.5632 * math.pow(w, 3));

// SAAO: v1 = alat optik, v2 = naked eye. Positif = memenuhi
({double v1, double v2}) _saao(double moonAltTopo, double daz) => (
      v1: moonAltTopo - (6.36 - 0.0928 * daz - 0.0048 * daz * daz),
      v2: moonAltTopo - (8.257 - 0.0928 * daz - 0.0048 * daz * daz),
    );

// ───────────────────────────────────────────────────────────────────
// BISECTION GENERIK (FIXED)
// fVal: nilai fungsi (negativeInfinity = tidak valid / belum ijtimak /
//       tidak ada sunset → diperlakukan sebagai TIDAK visibel)
// Return:
//   180.0  → seluruh baris visibel
//   null   → tidak ada yang visibel
//   lon    → batas zona (visibel di sisi barat)
// ───────────────────────────────────────────────────────────────────
double? _bisect(
  double Function(double) fVal,
  double threshold, {
  int iters = 12,
}) {
  bool vis(double lon) {
    final v = fVal(lon);
    return v != double.negativeInfinity && v >= threshold;
  }

  final west = vis(-180.0);
  final east = vis(180.0);

  if (west && east) return 180.0;
  if (!west && !east) return null;

  // lonVis = titik visibel, lonInv = titik tidak visibel
  double lonVis = west ? -180.0 : 180.0;
  double lonInv = west ? 180.0 : -180.0;
  for (int i = 0; i < iters; i++) {
    final m = (lonVis + lonInv) / 2.0;
    if (vis(m)) {
      lonVis = m;
    } else {
      lonInv = m;
    }
  }
  final r = (lonVis + lonInv) / 2.0;
  return (r < -180.0 || r > 180.0) ? null : r;
}

// ───────────────────────────────────────────────────────────────────
// BISECTION: moonTopoAlt (htoc) < 0 — kurva merah 1
// ───────────────────────────────────────────────────────────────────
double? _bisectMoonAlt0(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  dynamic sn,
  dynamic mo,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double? altAt(double lon) {
    final s = _calcSunset(tglM, blnM, thnM, lat, lon, sn, dt, mf, jdCalc);
    if (s == null) return null;
    return mo.moonTopocentricAltitude(
        s.jdSunset, s.dltT, lon, lat, 0.0, 1010.0, 10.0, "htoc");
  }

  final aW = altAt(-180.0);
  final aE = altAt(180.0);
  if (aW == null) return null;
  if (aW < 0.0) return -180.0;
  if (aE != null && aE >= 0.0) return null;
  double lonA = -180.0, lonB = 180.0, lonM = 0.0;
  double? alt = altAt(0.0);
  for (int i = 0; i <= 10; i++) {
    if (alt == null) return null;
    alt >= 0.0 ? lonA = lonM : lonB = lonM;
    lonM = (lonA + lonB) / 2.0;
    alt = altAt(lonM);
  }
  return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
}

// ───────────────────────────────────────────────────────────────────
// BISECTION: ijtimak topo setelah sunset — kurva merah 2
// ───────────────────────────────────────────────────────────────────
double? _bisectIjtimakTopo(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  int blnH,
  int thnH,
  dynamic sn,
  dynamic mo,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double fAt(double lon) {
    final s = _calcSunset(tglM, blnM, thnM, lat, lon, sn, dt, mf, jdCalc);
    if (s == null) return double.negativeInfinity;
    return s.jdSunset -
        mo.topocentricConjunction(blnH, thnH, s.dltT, lon, lat, 0.0, "Ijtima");
  }

  final fW = fAt(-180.0);
  final fE = fAt(180.0);
  if (fW == double.negativeInfinity) return null;
  if (fW < 0.0) return -180.0;
  if (fE != double.negativeInfinity && fE >= 0.0) return null;
  double lonA = -180.0, lonB = 180.0, lonM = 0.0, fM = fAt(0.0);
  for (int i = 0; i <= 10; i++) {
    if (fM == double.negativeInfinity) return null;
    fM >= 0.0 ? lonA = lonM : lonB = lonM;
    lonM = (lonA + lonB) / 2.0;
    fM = fAt(lonM);
  }
  return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
}

// ───────────────────────────────────────────────────────────────────
// BISECTION: garis ketinggian (htoc = altDeg)
// ───────────────────────────────────────────────────────────────────
double? _bisectAltLine(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  double altDeg,
  dynamic sn,
  dynamic mo,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double? altAt(double lon) {
    final s = _calcSunset(tglM, blnM, thnM, lat, lon, sn, dt, mf, jdCalc);
    if (s == null) return null;
    return mo.moonTopocentricAltitude(
        s.jdSunset, s.dltT, lon, lat, 0.0, 1010.0, 10.0, "htoc");
  }

  final aW = altAt(-180.0);
  final aE = altAt(180.0);
  if (aW == null) return null;
  if (aW >= altDeg && (aE == null || aE >= altDeg)) return -180.0;
  if (aW < altDeg && (aE == null || aE < altDeg)) return null;
  double lonA = aW >= altDeg ? -180.0 : 180.0;
  double lonB = aW >= altDeg ? 180.0 : -180.0;
  double lonM = (lonA + lonB) / 2.0;
  double? altM = altAt(lonM);
  for (int i = 0; i <= 12; i++) {
    if (altM == null) return null;
    altM >= altDeg ? lonA = lonM : lonB = lonM;
    lonM = (lonA + lonB) / 2.0;
    altM = altAt(lonM);
  }
  return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
}

// ───────────────────────────────────────────────────────────────────
// BISECTION: garis SUNSET = jam 00:00 UT (Ghurub00UT)
// ───────────────────────────────────────────────────────────────────
int _ghurub00UTCode(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  double lon,
  dynamic sn,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double jSS = 0.0, cosHaS = 0.0;
  for (int itr = 0; itr < 2; itr++) {
    final jd = jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0);
    final dltT = dt.deltaT(jd);
    final decS = sn.sunGeocentricDeclination(jd, dltT);
    final sdS = sn.sunGeocentricSemidiameter(jd, dltT);
    final eot = sn.equationOfTime(jd, dltT);
    final altS = -(sdS + 34.16 / 60.0 - 0.0024);
    cosHaS = (math.sin(mf.rad(altS)) -
            math.sin(mf.rad(lat)) * math.sin(mf.rad(decS))) /
        (math.cos(mf.rad(lat)) * math.cos(mf.rad(decS)));
    if (cosHaS.abs() < 1) {
      jSS = mf.deg(math.acos(cosHaS)) / 15.0 + 12.0 - eot - lon / 15.0;
    }
  }
  if (cosHaS.abs() >= 1) return 0; // tidak ada sunset
  return jSS < 24.0 ? 1 : 2;
}

double? _bisectSunset00UT(
  int tglM,
  int blnM,
  int thnM,
  double lat,
  dynamic sn,
  DynamicalTime dt,
  MathFunction mf,
  JulianDay jdCalc,
) {
  double lonA = 185.0;
  double lonB = -185.0;
  double lonM = (lonA + lonB) / 2.0;
  int code = _ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn, dt, mf, jdCalc);

  for (int i = 0; i <= 10; i++) {
    if (code == 1) {
      lonA = lonM;
      lonM = (lonA + lonB) / 2.0;
      code = _ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn, dt, mf, jdCalc);
    } else if (code == 2) {
      lonB = lonM;
      lonM = (lonA + lonB) / 2.0;
      code = _ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn, dt, mf, jdCalc);
    } else {
      return null;
    }
  }
  return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
}

List<Map<String, dynamic>> _processLatBatch(Map<String, dynamic> args) {
  final tglM = args['tglM'] as int;
  final blnM = args['blnM'] as int;
  final thnM = args['thnM'] as int;
  final blnH = args['blnH'] as int;
  final thnH = args['thnH'] as int;
  final jdIjtGeo = args['jdIjtimakGeo'] as double;
  final method = args['method'] as String;
  final akurasi = args['akurasi'] as String? ?? 'Akurasi Sedang';
  final latList =
      (args['latList'] as List).map((v) => (v as num).toDouble()).toList();

  final dynamic sn;
  final dynamic mo;

  if (akurasi == 'Akurasi Sedang') {
    sn = SunCalculator(); // Meeus - lebih cepat
    mo = MoonCalculator(); // Meeus - lebih cepat
  } else {
    sn = SunFunction(); // VSOP87 - lebih akurat
    mo = MoonFunction(); // ELP-MPP02 - lebih akurat
  }

  final dt = DynamicalTime();
  final mf = MathFunction();
  final jd = JulianDay();

  return latList.map((lat) {
    // Kurva merah (semua metode)
    final lonMA0 = _bisectMoonAlt0(tglM, blnM, thnM, lat, sn, mo, dt, mf, jd);
    final lonIjtT = _bisectIjtimakTopo(
        tglM, blnM, thnM, lat, blnH, thnH, sn, mo, dt, mf, jd);
    double? lonMerah;
    if (lonMA0 != null && lonIjtT != null) {
      lonMerah = lonMA0 < lonIjtT ? lonMA0 : lonIjtT;
    } else {
      lonMerah = lonMA0 ?? lonIjtT;
    }

    // Garis ketinggian (semua metode)
    final altLines = kAltitudeLines
        .map((deg) =>
            _bisectAltLine(tglM, blnM, thnM, lat, deg, sn, mo, dt, mf, jd))
        .toList();

    // Garis sunset = jam 00:00 UT (Ghurub00UT) — hanya untuk IR Turki/KHGT
    double? lonSunset00UT;
    if (method == 'IR Turki/KHGT') {
      lonSunset00UT = _bisectSunset00UT(tglM, blnM, thnM, lat, sn, dt, mf, jd);
    }

    // Zona per metode
    List<double?> zones;
    switch (method) {
      case 'Odeh':
        zones = kOdehThresholds
            .map((thr) => _bisect(
                  (lon) {
                    final v = _sunsetValues(tglM, blnM, thnM, lat, lon,
                        jdIjtGeo, sn, mo, dt, mf, jd);
                    return v == null
                        ? double.negativeInfinity
                        : _qOdeh(v.arcv, v.w);
                  },
                  thr,
                ))
            .toList();
        break;

      case 'Yallop':
        zones = kYallopThresholds
            .map((thr) => _bisect(
                  (lon) {
                    final v = _sunsetValues(tglM, blnM, thnM, lat, lon,
                        jdIjtGeo, sn, mo, dt, mf, jd);
                    return v == null
                        ? double.negativeInfinity
                        : _qYallop(v.arcvGeo, v.wYallop);
                  },
                  thr,
                ))
            .toList();
        break;

      case 'Maunder':
        zones = [
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              return v == null
                  ? double.negativeInfinity
                  : _maunder(v.arcv, v.daz);
            },
            0.0,
          )
        ];
        break;

      case 'SAAO':
        // zona 0 = naked eye (DALT2), zona 1 = alat optik (DALT1)
        zones = [
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              return v == null
                  ? double.negativeInfinity
                  : _saao(v.moonAltTopo, v.daz).v2;
            },
            0.0,
          ),
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              return v == null
                  ? double.negativeInfinity
                  : _saao(v.moonAltTopo, v.daz).v1;
            },
            0.0,
          ),
        ];
        break;

      case 'Bruin':
        zones = [
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              return v == null ? double.negativeInfinity : _bruin(v.arcv, v.w);
            },
            0.0,
          )
        ];
        break;

      case 'IR MABIMS':
        // AND: moonAltMari >= 3° AND eloGeo >= 6.4°
        zones = [
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              if (v == null) return double.negativeInfinity;
              return math.min(v.moonAltMari - 3.0, v.eloGeo - 6.4);
            },
            0.0,
          )
        ];
        break;

      case 'IR Turki/KHGT':
        // AND: moonAltGeo >= 5° AND eloGeo >= 8°
        zones = [
          _bisect(
            (lon) {
              final v = _sunsetValues(
                  tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo, dt, mf, jd);
              if (v == null) return double.negativeInfinity;
              return math.min(v.moonAltGeo - 5.0, v.eloGeo - 8.0);
            },
            0.0,
          )
        ];
        break;

      default:
        zones = [null];
    }

    return <String, dynamic>{
      'lat': lat,
      'zones': zones,
      'merah': lonMerah,
      'altLines': altLines,
      'sunset00UT': lonSunset00UT,
    };
  }).toList();
}

// ───────────────────────────────────────────────────────────────────
// FAJAR NEW ZEALAND (NZ) dalam UT
// ───────────────────────────────────────────────────────────────────
double _calcFajarNZUTC(
  double jdIjtGeo,
  double hmF,
  dynamic sn,
  MathFunction mf,
) {
  const double lonNZ = 174.0 + 48.0 / 60.0;
  const double latNZ = -(41.0 + 19.0 / 60.0);
  const double tzNZ = 12.0;
  final double kwd = (lonNZ - (tzNZ * 15.0)) / 15.0;

  final double jdMidnight = (jdIjtGeo + 0.5).floorToDouble() - 0.5;
  final double jdfp = jdMidnight + 17 / 24.0;

  final dek = sn.sunGeocentricDeclination(jdfp, 0.0);
  final eqt = sn.equationOfTime(jdfp, 0.0);

  final cosHAm = (math.sin(mf.rad(hmF)) -
          math.sin(mf.rad(latNZ)) * math.sin(mf.rad(dek))) /
      (math.cos(mf.rad(latNZ)) * math.cos(mf.rad(dek)));

  final ham = mf.deg(math.acos(cosHAm.clamp(-1.0, 1.0)));
  final awf = 12.0 - eqt - ham / 15.0 - kwd;

  double awfUTC = (awf - 12.0) % 24.0;
  if (awfUTC < 0) awfUTC += 24.0;

  final double jdFajar1 = jdMidnight + awfUTC / 24.0;

  // Iterasi 2
  final dek2 = sn.sunGeocentricDeclination(jdFajar1, 0.0);
  final eqt2 = sn.equationOfTime(jdFajar1, 0.0);

  final cosHAm2 = (math.sin(mf.rad(hmF)) -
          math.sin(mf.rad(latNZ)) * math.sin(mf.rad(dek2))) /
      (math.cos(mf.rad(latNZ)) * math.cos(mf.rad(dek2)));
  final ham2 = mf.deg(math.acos(cosHAm2.clamp(-1.0, 1.0)));

  final awf2 = 12.0 - eqt2 - ham2 / 15.0 - kwd;
  double awfUTC2 = (awf2 - 12.0) % 24.0;
  if (awfUTC2 < 0) awfUTC2 += 24.0;

  return jdMidnight + awfUTC2 / 24.0;
}

// ───────────────────────────────────────────────────────────────────
// ENTRY POINT
// ───────────────────────────────────────────────────────────────────
Future<Map<String, dynamic>> computeVisibilityIsolate(
    Map<String, dynamic> paramsMap) async {
  final p = VisibilityComputeParams.fromMap(paramsMap);

  final svcGeo = PetaVisibilitasService();
  final preGeo = svcGeo.preHitung(blnH: p.blnH, thnH: p.thnH);
  final double jdIjtGeo = preGeo.jdIjtimak;

  final jdCalc = JulianDay();
  final double jdHitung = jdIjtGeo + p.tbhHari;
  final int tglM = int.parse(jdCalc.jdkm(jdHitung, 0.0, 'TGL'));
  final int blnM = int.parse(jdCalc.jdkm(jdHitung, 0.0, 'BLN'));
  final int thnM = int.parse(jdCalc.jdkm(jdHitung, 0.0, 'THN'));

  final List<double> allLats = [];
  for (double lat = 65.0; lat >= -65.0; lat -= p.latStep) {
    allLats.add(lat);
  }

  const int nBatch = 4;
  final int batchSize = (allLats.length / nBatch).ceil();
  final futures = <Future<List<Map<String, dynamic>>>>[];
  for (int b = 0; b < nBatch; b++) {
    final start = b * batchSize;
    final end = math.min(start + batchSize, allLats.length);
    if (start >= allLats.length) break;
    futures.add(Isolate.run(() => _processLatBatch({
          'tglM': tglM,
          'blnM': blnM,
          'thnM': thnM,
          'blnH': p.blnH,
          'thnH': p.thnH,
          'jdIjtimakGeo': jdIjtGeo,
          'method': p.method,
          'akurasi': p.akurasi,
          'latList': allLats.sublist(start, end),
        })));
  }

  final allResults = (await Future.wait(futures)).expand((b) => b).toList()
    ..sort((a, b) => (b['lat'] as double).compareTo(a['lat'] as double));

  // Catmull-Rom spline (hasil di-clamp ke [-180, 180])
  List<List<double>> smooth(List<List<double>> pts, {int sub = 8}) {
    if (pts.length < 4) return pts;
    final out = <List<double>>[];
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[(i - 1).clamp(0, pts.length - 1)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[(i + 2).clamp(0, pts.length - 1)];
      for (int s = 0; s < sub; s++) {
        final t = s / sub, t2 = t * t, t3 = t2 * t;
        final lat = 0.5 *
            ((2 * p1[0]) +
                (-p0[0] + p2[0]) * t +
                (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
                (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3);
        final lon = 0.5 *
            ((2 * p1[1]) +
                (-p0[1] + p2[1]) * t +
                (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
                (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3);
        out.add([lat, lon.clamp(-180.0, 180.0).toDouble()]);
      }
    }
    out.add(pts.last);
    return out;
  }

  // Poligon dari tepi (SEMUA baris lintang, tanpa celah).
  // sideLon = -180 (zona hijau, diisi ke barat) atau +180 (merah, ke timur)
  List<List<double>> buildPoly(List<List<double>> edge, double sideLon) {
    if (edge.isEmpty) return [];
    // Semua baris menempel di sisi → zona kosong
    if (edge.every((e) => (e[1] - sideLon).abs() < 1e-6)) return [];
    final sr = smooth(edge);
    final poly = <List<double>>[...sr];
    for (int i = edge.length - 1; i >= 0; i--) {
      poly.add([edge[i][0], sideLon]);
    }
    poly.add(poly.first);
    return poly;
  }

  // Jumlah zona per metode
  int nZones;
  switch (p.method) {
    case 'Odeh':
      nZones = 3;
      break;
    case 'Yallop':
      nZones = 4;
      break;
    case 'SAAO':
      nZones = 2;
      break;
    default:
      nZones = 1;
  }

  // Zona hijau/kriteria: baris tanpa zona → batas = -180 (kosong)
  final List<List<List<double>>> polygons = [];
  for (int zi = 0; zi < nZones; zi++) {
    final List<List<double>> edge = [];
    for (final row in allResults) {
      final lon = (row['zones'] as List)[zi] as double?;
      edge.add([(row['lat'] as double), lon ?? -180.0]);
    }
    polygons.add(buildPoly(edge, -180.0));
  }

  // Zona merah (index terakhir): baris tanpa merah → batas = +180 (kosong)
  {
    final List<List<double>> edge = [];
    for (final row in allResults) {
      final lon = row['merah'] as double?;
      edge.add([(row['lat'] as double), lon ?? 180.0]);
    }
    polygons.add(buildPoly(edge, 180.0));
  }

  // Garis ketinggian
  final List<List<List<double>>> altitudeLines = [];
  for (int ai = 0; ai < kAltitudeLines.length; ai++) {
    final List<List<double>> pts = [];
    for (final row in allResults) {
      final lon = (row['altLines'] as List)[ai] as double?;
      if (lon != null && lon > -180.0) pts.add([(row['lat'] as double), lon]);
    }
    altitudeLines.add(pts.length < 2 ? [] : smooth(pts, sub: 6));
  }

  // Garis sunset = jam 00:00 UT (Ghurub00UT) — hanya untuk IR Turki/KHGT
  List<List<double>> sunset00UTLine = [];
  Map<String, double>? firstVisibleCoord;

  if (p.method == 'IR Turki/KHGT') {
    final List<List<double>> pts = [];
    for (final row in allResults) {
      final lon = row['sunset00UT'] as double?;
      if (lon != null && lon >= -180.0 && lon <= 180.0) {
        pts.add([(row['lat'] as double), lon]);
      }
    }
    sunset00UTLine = pts.length < 2 ? [] : smooth(pts, sub: 6);

    double? maxLon;
    double? maxLat;
    for (final row in allResults) {
      final lon = (row['zones'] as List)[0] as double?;
      if (lon != null && lon > -180.0 && lon < 180.0) {
        if (maxLon == null || lon > maxLon) {
          maxLon = lon;
          maxLat = row['lat'] as double;
        }
      }
    }
    if (maxLon != null && maxLat != null) {
      firstVisibleCoord = {'lat': maxLat, 'lon': maxLon};
    }
  }

  // Ijtimak Geosentris vs Fajar NZ — hanya untuk IR Turki/KHGT
  double? jdFajarNZ;
  bool? ijtimakSebelumFajarNZ;

  if (p.method == 'IR Turki/KHGT') {
    final dynamic snNZ;
    if (p.akurasi == 'Akurasi Sedang') {
      snNZ = SunCalculator();
    } else {
      snNZ = SunFunction();
    }

    final mf = MathFunction();

    jdFajarNZ = _calcFajarNZUTC(jdIjtGeo, p.subuhAngle, snNZ, mf);
    ijtimakSebelumFajarNZ = jdIjtGeo < jdFajarNZ;
  }

  return {
    'polygons': polygons,
    'altitudeLines': altitudeLines,
    'sunset00UTLine': sunset00UTLine,
    'firstVisibleCoord': firstVisibleCoord,
    'info': {
      'jdIjtimak': jdIjtGeo,
      'tglM': tglM,
      'blnM': blnM,
      'thnM': thnM,
      'jdFajarNZ': jdFajarNZ,
      'ijtimakSebelumFajarNZ': ijtimakSebelumFajarNZ,
    },
  };
}

// ═══════════════════════════════════════════════════════════════════
// PEMBUNGKUS PUBLIK UNTUK UJI PARITAS (bukan bagian file asli)
// ═══════════════════════════════════════════════════════════════════
dynamic _snFor(String a) => a == 'meeus' ? SunCalculator() : SunFunction();
dynamic _moFor(String a) => a == 'meeus' ? MoonCalculator() : MoonFunction();

double pQOdeh(double a, double w) => _qOdeh(a, w);
double pQYallop(double a, double w) => _qYallop(a, w);
double pMaunder(double a, double d) => _maunder(a, d);
double pBruin(double a, double w) => _bruin(a, w);
Map<String, double> pSaao(double h, double d) {
  final r = _saao(h, d);
  return {'v1': r.v1, 'v2': r.v2};
}

Map<String, double>? pCalcSunset(
    int t, int b, int y, double lat, double lon, String a) {
  final r = _calcSunset(t, b, y, lat, lon, _snFor(a), DynamicalTime(),
      MathFunction(), JulianDay());
  return r == null ? null : {'jdSunset': r.jdSunset, 'dltT': r.dltT};
}

Map<String, double>? pSunsetValues(int t, int b, int y, double lat,
    double lon, double jdIjt, String a) {
  final v = _sunsetValues(t, b, y, lat, lon, jdIjt, _snFor(a), _moFor(a),
      DynamicalTime(), MathFunction(), JulianDay());
  if (v == null) return null;
  return {
    'moonAltTopo': v.moonAltTopo,
    'moonAltMari': v.moonAltMari,
    'moonAltGeo': v.moonAltGeo,
    'sunAltTopo': v.sunAltTopo,
    'arcv': v.arcv,
    'arcvGeo': v.arcvGeo,
    'daz': v.daz,
    'eloGeo': v.eloGeo,
    'w': v.w,
    'wYallop': v.wYallop,
  };
}

double? pBisectMoonAlt0(int t, int b, int y, double lat, String a) =>
    _bisectMoonAlt0(t, b, y, lat, _snFor(a), _moFor(a), DynamicalTime(),
        MathFunction(), JulianDay());

double? pBisectIjtimakTopo(
        int t, int b, int y, double lat, int bh, int th, String a) =>
    _bisectIjtimakTopo(t, b, y, lat, bh, th, _snFor(a), _moFor(a),
        DynamicalTime(), MathFunction(), JulianDay());

double? pBisectAltLine(
        int t, int b, int y, double lat, double alt, String a) =>
    _bisectAltLine(t, b, y, lat, alt, _snFor(a), _moFor(a), DynamicalTime(),
        MathFunction(), JulianDay());

int pGhurub00UTCode(int t, int b, int y, double lat, double lon, String a) =>
    _ghurub00UTCode(t, b, y, lat, lon, _snFor(a), DynamicalTime(),
        MathFunction(), JulianDay());

double? pBisectSunset00UT(int t, int b, int y, double lat, String a) =>
    _bisectSunset00UT(t, b, y, lat, _snFor(a), DynamicalTime(),
        MathFunction(), JulianDay());

double pCalcFajarNZUTC(double jdIjt, double hmF, String a) =>
    _calcFajarNZUTC(jdIjt, hmF, _snFor(a), MathFunction());

/// Bisection generik dengan fungsi uji linear f(lon) = lon * k + c
/// (−inf bila lon > batasInvalid).
double? pBisectLinear(double k, double c, double thr, double batasInvalid) =>
    _bisect((lon) => lon > batasInvalid ? double.negativeInfinity : lon * k + c,
        thr);

List<Map<String, dynamic>> pProcessLatBatch(Map<String, dynamic> args) =>
    _processLatBatch(args);
