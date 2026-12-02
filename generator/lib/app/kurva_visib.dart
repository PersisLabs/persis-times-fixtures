// EKSTRAK dari aplikasi PERSIS TIMES: lib/pages/almanak_page/tabs/kurva_visib_tab.dart
// Bagian murni-komputasi disalin verbatim (konstanta, _CityPoint, _refsFor, _toMari, _odehQ,
// computeKurvaVisibIsolate). Method painter _dazAt/_fromMari/_odeh disalin dengan field
// `sunAlt`/`moonSd` dijadikan parameter. Pembungkus publik di bagian akhir.
import 'dart:math' as math;
import 'package:persis_times/persis_times.dart';

const double kMabims238AltMari = 2.0; // tinggi mar'i
const double kMabims238Elong = 3.0; // elongasi (T)
const double kMabims364AltMari = 3.0; // tinggi mar'i
const double kMabims364Elong = 6.4; // elongasi (T / G)
const double kIstanbulAlt = 5.0; // tinggi (pada sumbu tinggi mar'i)
const double kIstanbulElong = 8.0; // elongasi geosentris
const double kDanjonElong = 7.0; // elongasi toposentris
const double kQrnuElong = 9.9; // elongasi geosentris

/// Refraksi ufuk baku (34'): ufuk hakiki berada +0,5667° di atas ufuk mar'i.
/// Sumbu Y diagram = tinggi mar'i (htoc), 0° = ufuk mar'i.
const double kRefraksiUfuk = 0.5667;


// Nilai bawaan bila belum dihitung / data tidak cukup
const double _kDefSunAlt = -0.8333;
const double _kDefSunMari = -0.27; // tinggi mar'i pusat Matahari saat ghurub
const double _kDefDelta = 0.9; // paralaks tinggi Bulan (derajat)
const double _kDefMoonSd = 0.259;
const double _kDefSunSd = 0.267; // semidiameter Matahari (derajat)
const _kMonths = [
  'al-Muharram',
  'Shafar',
  'Rabiul Awwal',
  'Rabiul Akhir',
  'Jumadal Ula',
  'Jumadal Akhirah',
  'Rajab',
  'Syaban',
  'Ramadhan',
  'Syawwal',
  'Zulqadah',
  'Zulhijjah',
];
class _CityPoint {
  final String key, name, prov;
  final double daz,
      altTopo,
      altMari,
      eloGeo,
      eloTopo,
      sunAlt,
      sunMari,
      moonSd,
      sunSd,
      par;
  final bool belumIjtimak;
  const _CityPoint({
    required this.key,
    required this.name,
    required this.prov,
    required this.daz,
    required this.altTopo,
    required this.altMari,
    required this.eloGeo,
    required this.eloTopo,
    required this.sunAlt,
    required this.sunMari,
    required this.moonSd,
    required this.sunSd,
    required this.par,
    required this.belumIjtimak,
  });

  factory _CityPoint.fromMap(Map m) => _CityPoint(
        key: m['key'] as String,
        name: m['name'] as String,
        prov: m['prov'] as String,
        daz: (m['daz'] as num).toDouble(),
        altTopo: (m['altTopo'] as num).toDouble(),
        altMari: (m['altMari'] as num).toDouble(),
        eloGeo: (m['eloGeo'] as num).toDouble(),
        eloTopo: (m['eloTopo'] as num).toDouble(),
        sunAlt: (m['sunAlt'] as num).toDouble(),
        sunMari: (m['sunMari'] as num).toDouble(),
        moonSd: (m['moonSd'] as num).toDouble(),
        sunSd: ((m['sunSd'] as num?) ?? _kDefSunSd).toDouble(),
        par: (m['par'] as num).toDouble(),
        belumIjtimak: m['belum'] as bool,
      );

  bool get mabims364G =>
      !belumIjtimak &&
      altMari >= kMabims364AltMari &&
      eloGeo >= kMabims364Elong;

  /// Paralaks tinggi Bulan (derajat) = jarak turun lingkaran geosentris
  /// pada kriteria G (dari parallaxInTheMoonAltitude library).
  double get delta => par;

  /// Zona Odeh (A–D) atau null bila belum ijtimak.
  String? get odehZone {
    if (belumIjtimak) return null;
    final q = _odehQ(altTopo, daz, sunAlt, moonSd);
    if (q >= 5.65) return 'A';
    if (q >= 2.0) return 'B';
    if (q >= -0.96) return 'C';
    return 'D';
  }
}
class _Refs {
  final double sunAlt, sunMari, delta, moonSd, sunSd;
  const _Refs(this.sunAlt, this.sunMari, this.delta, this.moonSd, this.sunSd);
}
_Refs _refsFor(List<_CityPoint> pts) {
  if (pts.isEmpty) {
    return const _Refs(
        _kDefSunAlt, _kDefSunMari, _kDefDelta, _kDefMoonSd, _kDefSunSd);
  }
  double s = 0, sm = 0, sd = 0, ssd = 0;
  for (final p in pts) {
    s += p.sunAlt;
    sm += p.sunMari;
    sd += p.moonSd;
    ssd += p.sunSd;
  }
  final ok = pts.where((p) => !p.belumIjtimak).toList();
  double dl = 0;
  for (final p in ok) {
    dl += p.delta;
  }
  return _Refs(
    s / pts.length,
    sm / pts.length,
    ok.isEmpty ? _kDefDelta : dl / ok.length,
    sd / pts.length,
    ssd / pts.length,
  );
}
double _rad(double d) => d * math.pi / 180.0;
double _deg(double r) => r * 180.0 / math.pi;

final SunFunction _sunRef = SunFunction();

/// Tinggi hakiki → tinggi mar'i memakai refraksi library PERSIS TIMES
/// (P = 1010, T = 10 °C, sama dengan isolate). Di bawah −1° formula refraksi
/// tidak berlaku → nilai refraksi pada −1° dipakai konstan (tetap kontinu).
double _toMari(double h) =>
    h +
    _sunRef.atmosphericRefractionFromAirlessAltitude(
        math.max(h, -1.0), 1010, 10);

double _odehQ(double h, double daz, double sunAlt, double moonSd) {
  final cosE = math.sin(_rad(h)) * math.sin(_rad(sunAlt)) +
      math.cos(_rad(h)) * math.cos(_rad(sunAlt)) * math.cos(_rad(daz));
  final w = moonSd * (1.0 - cosE) * 60.0;
  final f = -0.1018 * w * w * w + 0.7319 * w * w - 6.3226 * w + 7.1651;
  return (h - sunAlt) - f;
}

// ═══════════════════════════════════════════════════════════════════
// ISOLATE — semua angka dari library PERSIS TIMES
// ═══════════════════════════════════════════════════════════════════
double _n(dynamic v) => (v as num).toDouble();

Map<String, dynamic> computeKurvaVisibIsolate(Map<String, dynamic> p) {
  final blnH = p['blnH'] as int;
  final thnH = p['thnH'] as int;
  final tbhHari = p['tbhHari'] as int;
  final cityList = (p['cities'] as List).cast<Map>();

  const double tz = 7.0; // tanggal sipil WIB, seperti gambar RHI
  final jdCalc = JulianDay();
  final mf = MathFunction();
  final dt = DynamicalTime();
  final svc = HisabAwalBulanService();
  final moonFn = MoonFunction();
  final sunFn = SunFunction();

  // Tanggal acuan (tanggal sipil WIB) dari ijtimak geosentris + tbhHari.
  final approxIjt = moonFn.geocentricConjunction(blnH, thnH, 0.0, 'Ijtima');
  final dT0 = dt.deltaT(approxIjt.floorToDouble() + 0.5);
  final jdIjtRef = moonFn.geocentricConjunction(blnH, thnH, dT0, 'Ijtima');
  int civilDay(double jd, double zone) =>
      (jd + tbhHari + zone / 24.0 + 0.5).floor();
  final int refDay = civilDay(jdIjtRef, tz);

  final points = <Map<String, dynamic>>[];
  Map<String, dynamic>? meta;

  for (final c in cityList) {
    try {
      final lat = _n(c['lat']);
      final lon = _n(c['lon']);

      final double elev = c['elev'] != null ? _n(c['elev']) : 0.0;
      final double ctz = c['tz'] != null ? _n(c['tz']) : tz;
      // sesuaikan agar tanggal sipil LOKAL lokasi = tanggal acuan
      final int tbhKota = tbhHari + (refDay - civilDay(jdIjtRef, ctz));

      final rs = svc.hitung(
        blnH: blnH,
        thnH: thnH,
        gLon: lon,
        gLat: lat,
        tmZn: ctz,
        elev: elev, // lokasi daftar = 0 (permukaan laut); manual = input
        pres: 1010,
        temp: 10,
        tbhHari: tbhKota,
        optKriteria: 1,
      );

      final double jdSunset = _n(rs.sunsetJD);
      final double jdIjt = _n(rs.geojdIjtimak);

      // ── Posisi Matahari & Bulan langsung dari library PERSIS TIMES ──
      final double dT = dt.deltaT(jdSunset);
      const double pres = 1010, temp = 10;

      // tinggi toposentris pusat: airless (htc) dan mar'i/observed (htoc)
      final double mTopo = _n(moonFn.moonTopocentricAltitude(
          jdSunset, dT, lon, lat, elev, pres, temp, 'htc'));
      double mMari = _n(moonFn.moonTopocentricAltitude(
          jdSunset, dT, lon, lat, elev, pres, temp, 'htoc'));
      final double sTopo = _n(sunFn.sunTopocentricAltitude(
          jdSunset, dT, lon, lat, elev, pres, temp, 'htc'));
      double sMari = _n(sunFn.sunTopocentricAltitude(
          jdSunset, dT, lon, lat, elev, pres, temp, 'htoc'));
      // rumus refraksi tidak berlaku jauh di bawah ufuk → pakai airless
      if (!mMari.isFinite || mTopo < -1.0) mMari = mTopo;
      if (!sMari.isFinite) sMari = sTopo;

      // elongasi geosentris & toposentris (pusat)
      final double eloGeo =
          _n(moonFn.moonSunGeocentricElongation(jdSunset, dT));
      final double eloTopo =
          _n(moonFn.moonSunTopocentricElongation(jdSunset, dT, lon, lat, elev));

      // paralaks tinggi Bulan: jarak turun lingkaran elongasi geosentris
      final double par =
          _n(moonFn.parallaxInTheMoonAltitude(jdSunset, dT, lon, lat, elev));

      double daz =
          _n(moonFn.moonTopocentricAzimuth(jdSunset, dT, lon, lat, elev)) -
              _n(sunFn.sunTopocentricAzimuth(jdSunset, dT, lon, lat, elev));
      while (daz > 180) {
        daz -= 360;
      }
      while (daz < -180) {
        daz += 360;
      }

      double sd = _kDefMoonSd;
      try {
        sd = _n(
            moonFn.moonTopocentricSemidiameter(jdSunset, dT, lon, lat, elev));
      } catch (_) {}

      double sunSd = _kDefSunSd;
      try {
        sunSd =
            _n(sunFn.sunTopocentricSemidiameter(jdSunset, dT, lon, lat, elev));
      } catch (_) {}

      points.add({
        'key': c['key'],
        'name': c['name'],
        'prov': c['prov'],
        'daz': daz,
        'altTopo': mTopo,
        'altMari': mMari,
        'eloGeo': eloGeo,
        'eloTopo': eloTopo,
        'sunAlt': sTopo,
        'sunMari': sMari,
        'moonSd': sd,
        'sunSd': sunSd,
        'par': par,
        'belum': jdSunset < jdIjt,
      });

      meta ??= () {
        final jdHitung = jdIjt + tbhHari;
        return <String, dynamic>{
          'bulan': '${_kMonths[blnH - 1]} $thnH H',
          'ijtimakDate': jdCalc.jdkm(jdIjt, tz, 'THNMHYNS'),
          'ijtimakTime': mf.dhhms(
            double.parse(jdCalc.jdkm(jdIjt, tz, 'JAMDES')),
            optResult: 'HH:MM:SS',
            secDecPlaces: 0,
            posNegSign: '',
          ),
          'hitungDate': jdCalc.jdkm(jdHitung, tz, 'THNMHYNS'),
        };
      }();
    } catch (_) {
      // lokasi yang gagal dihitung dilewati
    }
  }

  return {'points': points, 'meta': meta};
}


// ── Method painter (field → parameter) ─────────────────────────────
double _dazAt(double h, double elong, double sunAlt) {
  final v =
      (math.cos(_rad(elong)) - math.sin(_rad(h)) * math.sin(_rad(sunAlt))) /
          (math.cos(_rad(h)) * math.cos(_rad(sunAlt)));
  return _deg(math.acos(v.clamp(-1.0, 1.0)));
}

double _fromMari(double m) {
  double lo = -3.0, hi = 60.0;
  for (int i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2.0;
    if (_toMari(mid) < m) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2.0;
}

double? _odeh(double daz, double thr, double sunAlt, double moonSd) {
  double q(double h) => _odehQ(h, daz, sunAlt, moonSd);
  double lo = -6.0, hi = 40.0;
  if (q(lo) >= thr) return lo;
  if (q(hi) < thr) return null;
  for (int i = 0; i < 40; i++) {
    final m = (lo + hi) / 2.0;
    if (q(m) >= thr) {
      hi = m;
    } else {
      lo = m;
    }
  }
  return (lo + hi) / 2.0;
}

// ═══════════════════════════════════════════════════════════════════
// PEMBUNGKUS PUBLIK UNTUK UJI PARITAS
// ═══════════════════════════════════════════════════════════════════
double kvToMari(double h) => _toMari(h);
double kvOdehQ(double h, double daz, double s, double sd) =>
    _odehQ(h, daz, s, sd);
double kvDazAt(double h, double e, double s) => _dazAt(h, e, s);
double kvFromMari(double m) => _fromMari(m);
double? kvOdeh(double daz, double thr, double s, double sd) =>
    _odeh(daz, thr, s, sd);

/// Hasil compute + turunan (_CityPoint.odehZone, mabims364G, _refsFor).
Map<String, dynamic> kvCompute(Map<String, dynamic> p) {
  final r = computeKurvaVisibIsolate(p);
  final pts = (r['points'] as List)
      .map((m) => _CityPoint.fromMap(m as Map))
      .toList();
  final refs = _refsFor(pts);
  return {
    ...r,
    'zones': pts.map((c) => c.odehZone).toList(),
    'mabims364G': pts.map((c) => c.mabims364G).toList(),
    'refs': {
      'sunAlt': refs.sunAlt,
      'sunMari': refs.sunMari,
      'delta': refs.delta,
      'moonSd': refs.moonSd,
      'sunSd': refs.sunSd,
    },
  };
}
