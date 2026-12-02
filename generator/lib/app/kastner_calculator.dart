// SALINAN VERBATIM dari aplikasi PERSIS TIMES: lib/pages/almanak_page/services/kastner_calculator.dart
// kastner_calculator.dart
// Port Form32 (Visibilitas Hilal Model Kastner) dari VB.NET ke Dart.
//
// File ini TANPA import Flutter supaya ringan saat dijalankan di isolate
// (compute). Seluruh perhitungan astronomi memakai class asli library:
//   MoonFunction, SunFunction, JulianDay, DynamicalTime, MathFunction.
//
// Import memakai barrel `persis_times` (sama seperti hisab_tab.dart): harus
// meng-export MoonFunction, SunFunction, JulianDay, DynamicalTime, MathFunction.

import 'dart:math' as math;

import 'package:persis_times/persis_times.dart';

// ============================================================================
// MODEL
// ============================================================================

enum KastnerMode { kasatMata, binokular, teleskop }

extension KastnerModeX on KastnerMode {
  String get label => switch (this) {
        KastnerMode.kasatMata => 'Kasat Mata',
        KastnerMode.binokular => 'Binokular',
        KastnerMode.teleskop => 'Teleskop',
      };
}

/// Sama dengan daftar di JulianDay._nmBlnHDt (ejaan kanonik library).
const List<String> kBulanHijri = [
  'Al-Muharram',
  'Shafar',
  'Rabiul Awwal',
  'Rabiul Akhir',
  'Jumadal Ula',
  'Jumadal Akhirah',
  'Rajab',
  'Syaban',
  'Ramadhan',
  'Syawal',
  'Zulqadah',
  'Zulhijjah',
];

double _pow(num a, num b) => math.pow(a, b).toDouble();
double _log10(double x) => math.log(x) / math.ln10;
double _rad(double deg) => deg * math.pi / 180.0;

/// Faktor koreksi optik. VB: fkl* (langit latar), fkh* (hilal).
/// Urutan di Form33: n, t, Ds/D, usia, D, M, (theta_s hanya untuk hilal).
class KastnerOptics {
  final double n; // sigma permukaan
  final double t; // faktor transmisi
  final double dsD; // (Ds/D)
  final double usia; // tahun
  final double d; // diameter objektif (mm)
  final double m; // perbesaran
  final double thetaS; // arcsec (dipakai untuk Fr hilal)

  const KastnerOptics({
    this.n = 6,
    this.t = 0.95,
    this.dsD = 0,
    this.usia = 23,
    this.d = 66,
    this.m = 50,
    this.thetaS = 3,
  });

  double get ft => 1 / (_pow(t, n) * (1 - dsD * dsD));
  double get de => 7 * math.exp(-0.5 * _pow(usia / 100, 2));
  double get dm => d / m; // diameter exit pupil
  double get fp => de < dm ? _pow(d / (m * de), 2) : 1.0;
  double get fa => _pow(de / d, 2);
  double get fm => m * m;
  double get fr {
    final x = 2 * m * thetaS;
    return x > 900 ? math.sqrt(x / 900) : 1.0;
  }
}

/// Lokasi pengamat. lon: timur positif, lat: utara positif (derajat desimal).
/// [name] dalam format VB: "NEGARA Kota" (contoh "INDONESIA Bandung").
class KastnerObserver {
  final String name;
  final double lat;
  final double lon;
  final double elev;
  final double tz;
  final double temp;
  final double pres;

  const KastnerObserver({
    required this.name,
    required this.lat,
    required this.lon,
    this.elev = 0,
    this.tz = 7,
    this.temp = 10,
    this.pres = 1010,
  });
}

class KastnerInput {
  final int blnH; // 1..12
  final int thnH;
  final int tambahHari;
  final int jumlahMenit;
  final KastnerMode mode;
  final KastnerObserver obs;
  final KastnerOptics sky; // VB: fkl*
  final KastnerOptics hilal; // VB: fkh*

  const KastnerInput({
    required this.blnH,
    required this.thnH,
    required this.tambahHari,
    required this.jumlahMenit,
    required this.mode,
    required this.obs,
    required this.sky,
    required this.hilal,
  });
}

class KastnerResult {
  final KastnerMode mode;
  final String namaBulan;
  final int thnH;
  final String lokasi; // judul baris ke-2 (sebelum tanggal)
  final String masehi;
  final String sunsetStr;

  /// Menit sejak ghurub (x) dan Dm: dm[0]=k0,2  dm[1]=k0,4  dm[2]=k0,6.
  final List<int> menit;
  final List<List<double>> dm;

  /// Menit akhir senja sipil / nautikal / astronomis (-1 = tidak tercapai).
  final int twSipil;
  final int twNaut;
  final int twAstro;

  final List<String> firstStr; // jam pertama Dm >= ambang
  final List<String> maxStr; // jam Dm maksimum

  const KastnerResult({
    required this.mode,
    required this.namaBulan,
    required this.thnH,
    required this.lokasi,
    required this.masehi,
    required this.sunsetStr,
    required this.menit,
    required this.dm,
    required this.twSipil,
    required this.twNaut,
    required this.twAstro,
    required this.firstStr,
    required this.maxStr,
  });

  String toCsv() {
    final sb = StringBuffer('Menit,Dm_Bersih,Dm_Moderat,Dm_Kotor\n');
    for (var i = 0; i < menit.length; i++) {
      sb.writeln('${menit[i]},'
          '${dm[0][i].toStringAsFixed(8)},'
          '${dm[1][i].toStringAsFixed(8)},'
          '${dm[2][i].toStringAsFixed(8)}');
    }
    return sb.toString();
  }
}

// ============================================================================
// GabungkanKata (port dari VB)
// ============================================================================

/// Port persis dari VB GabungkanKata: "INDONESIA Bandung" -> "BANDUNG, INDONESIA".
String gabungkanKata(String kalimat) {
  final kata = kalimat.split(' ');
  switch (kata.length) {
    case 2:
      return '${kata[1].toUpperCase()}, ${kata[0]}';
    case 3:
      return '${kata[1].toUpperCase()} ${kata[2]}, ${kata[0]}';
    case 4:
      return '${kata[1].toUpperCase()} ${kata[2]} ${kata[3]}, ${kata[0]}';
    default:
      return 'Format kalimat tidak didukung.';
  }
}

/// Dipakai untuk judul grafik: pakai gabungkanKata, tapi kalau formatnya tidak
/// didukung tampilkan nama aslinya (bukan pesan error).
String lokasiUntukJudul(String raw) {
  var out = raw.trim();
  // Format VB "NEGARA Kota" (tanpa koma) -> "KOTA, Negara".
  // Nama yang sudah berkoma (mis. "Banda Aceh, Aceh") dipakai apa adanya.
  if (!out.contains(',')) {
    final r = gabungkanKata(out);
    if (r != 'Format kalimat tidak didukung.') out = r;
  }
  // Buang kata administratif di posisi mana pun
  out = out.replaceAll(
      RegExp(r'\b(KECAMATAN|KELURAHAN|DESA|KABUPATEN|KOTA)\b\s*',
          caseSensitive: false),
      '');
  // Rapikan koma ganda, spasi ganda, dan koma di ujung
  return out
      .replaceAll(RegExp(r'\s*,(\s*,)+'), ',')
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .replaceAll(RegExp(r'^[,\s]+|[,\s]+$'), '')
      .trim();
}

// ============================================================================
// KALKULATOR
// ============================================================================

/// Entry point untuk compute(): `compute(kastnerRun, input)`.
KastnerResult kastnerRun(KastnerInput input) => KastnerCalculator.hitung(input);

class KastnerCalculator {
  KastnerCalculator._();

  /// Ambang "hilal pertama terlihat". VB memakai Dm >= 1.
  /// (Makalah Utama & Siregar 2013 menyebut Dm > 0 sebagai terlihat.)
  static const double ambangDm = 1.0;

  static KastnerResult hitung(KastnerInput inp) {
    final obs = inp.obs;
    final lat = obs.lat, lon = obs.lon, elev = obs.elev;
    final pres = obs.pres, temp = obs.temp;

    final mo = MoonFunction();
    final sn = SunFunction();
    final dt = DynamicalTime();
    final jdc = JulianDay();
    final mf = MathFunction();

    String hhmmss(double jam) =>
        mf.dhhms(jam, optResult: 'HH:MM:SS', secDecPlaces: 0).toString();

    // --- Ijtimak geosentris & ghurub (urutan sama dengan VB) ---
    final jdNM = mo.geocentricConjunction(inp.blnH, inp.thnH, 0.0, 'Ijtima');
    final dltT = dt.deltaT(jdNM.floorToDouble() + 0.5);
    final jdNM2 = mo.geocentricConjunction(inp.blnH, inp.thnH, dltT, 'Ijtima');
    final jdGS =
        sn.jdGhurubSyams(jdNM2 + inp.tambahHari, lat, lon, elev, obs.tz);
    if (jdGS == 0.0) {
      throw StateError('Matahari tidak terbenam pada tanggal/lokasi ini.');
    }
    final jamGrb = double.parse(jdc.jdkm(jdGS, obs.tz, 'JAMDES'));
    final masehi =
        jdc.jdkm(jdGS, obs.tz, 'THNMHYNS'); // "Jum'at, 4 Oktober 2024 M"

    // Fb: teleskop = sqrt(2), binokular = 2 (sama di sisi langit & hilal,
    // sehingga saling meniadakan di Dm).
    final fb = inp.mode == KastnerMode.binokular ? 2.0 : math.sqrt2;

    const stepHari = 1 / 1440; // 1 menit
    double jd = jdGS;

    int twSipil = -1, twNaut = -1, twAstro = -1;
    final firstMin = List<int>.filled(3, -1);
    final maxMin = List<int>.filled(3, -1);
    final maxDm = List<double>.filled(3, -double.maxFinite);
    final turun = List<bool>.filled(3, false);
    bool found90 = false;

    final menit = <int>[];
    final dmList = <List<double>>[<double>[], <double>[], <double>[]];

    for (int i = 0; i <= inp.jumlahMenit; i++) {
      // CATATAN: opsi altitude harus huruf kecil ('htac'); opsi tak dikenal
      // diam-diam jatuh ke 'htc' (tanpa refraksi) di library.
      final altM = mo.moonTopocentricAltitude(
          jd, dltT, lon, lat, elev, pres, temp, 'htac');
      final mz = 90 - altM; // jarak zenit Bulan
      final sunAltV = sn.sunTopocentricAltitude(
          jd, dltT, lon, lat, elev, pres, temp, 'htac');
      final sunDep = -1 * sunAltV;
      final relAzm = (mo.moonTopocentricAzimuth(jd, dltT, lon, lat, elev) -
              sn.sunTopocentricAzimuth(jd, dltT, lon, lat, elev))
          .abs();

      // Kecerahan langit latar (Ls): interpolasi Log L pada z=90 dan z=30
      // (sama dengan workbook; eq. (4) untuk theta > theta0 tidak dipakai).
      double logLAt(double z) =>
          -1 * (7.5e-5 * z + 5.05e-3) * relAzm +
          (3.67e-4 * z - 0.458) * sunDep +
          9.17e-3 * z +
          3.525;
      final logL1 = logLAt(90);
      final logL2 = logLAt(30);
      final logLP = ((mz - 60) / 30) * logL1 + ((90 - mz) / 30) * logL2;
      final ls = 290 * _pow(10, logLP + 2.5);

      // Kecerahan Bulan di luar atmosfer
      final mpa = mo.moonTopocentricPhaseAngle(jd, dltT, lon, lat, elev);
      final elTp = mo.moonSunTopocentricElongation(jd, dltT, lon, lat, elev);
      final mvisM =
          -12.73 + 1.49 * _rad(mpa).abs() + 0.043 * _pow(_rad(mpa), 4);
      final sdm = mo.moonTopocentricSemidiameter(jd, dltT, lon, lat, elev);
      // VB & workbook memakai 22/7 (bukan pi); dipertahankan.
      final acDeg =
          0.5 * (22 / 7) * (sdm * sdm) * (1 + math.cos(_rad(180 - elTp)));
      final lMoon = (1 / acDeg) * _pow(2.51, 10 - mvisM);

      // Massa udara
      final first = math.cos(_rad(mz));
      final second = 0.025 * math.exp(-11 * math.cos(_rad(mz)));
      final xRaw = 1 / (first + second);
      final xFinal = xRaw < 0 ? double.nan : xRaw;

      // Akhir senja
      final sunDepth = -sunDep;
      if (twSipil == -1 && sunDepth <= -6) twSipil = i;
      if (twNaut == -1 && sunDepth <= -12) twNaut = i;
      if (twAstro == -1 && sunDepth <= -18) twAstro = i;

      // Redaman atmosfer: k = 0,2 / 0,4 / 0,6
      final lMoon2 = <double>[
        lMoon * math.exp(-0.2 * xFinal),
        lMoon * math.exp(-0.4 * xFinal),
        lMoon * math.exp(-0.6 * xFinal),
      ];

      final la1 = 290 + 105 * math.exp(-_pow(90 - mz, 2) / 1600.0);

      final dm = List<double>.filled(3, double.nan);
      if (inp.mode == KastnerMode.kasatMata) {
        for (var k = 0; k < 3; k++) {
          dm[k] = 2.5 * _log10(lMoon2[k] / (ls + la1));
        }
      } else {
        // Binokular / Teleskop (Schaefer): langit latar memakai Fp
        // (BUKAN D/M, itu bug di VB lama) -- sesuai workbook.
        final sky = inp.sky, hil = inp.hilal;
        final logT2 = (ls + la1) / (fb * sky.ft * sky.fp * sky.fa * sky.fm);
        final divH = fb * hil.ft * hil.fp * hil.fa * hil.fr;
        for (var k = 0; k < 3; k++) {
          dm[k] = 2.5 * _log10((lMoon2[k] / divH) / logT2);
        }
      }

      // Deteksi penurunan setelah puncak -> hentikan jika naik lagi
      for (var k = 0; k < 3; k++) {
        if (dm[k] < maxDm[k] - 0.1) turun[k] = true;
      }
      var stop = false;
      for (var k = 0; k < 3; k++) {
        if (turun[k] && dm[k] > maxDm[k]) stop = true;
      }
      if (stop) break;

      // Simpan titik sampai ada Dm <= -90
      if (!found90 && dm.every((v) => v.isFinite)) {
        if (dm.any((v) => v <= -90)) {
          found90 = true;
        } else {
          menit.add(i);
          for (var k = 0; k < 3; k++) {
            dmList[k].add(dm[k]);
          }
        }
      }

      // Jam pertama terlihat & puncak
      for (var k = 0; k < 3; k++) {
        if (firstMin[k] < 0 && dm[k] >= ambangDm) firstMin[k] = i;
      }
      for (var k = 0; k < 3; k++) {
        if (dm[k] > maxDm[k]) {
          maxDm[k] = dm[k];
          maxMin[k] = i;
        }
      }

      jd += stepHari;
    }

    String jam(int m) => hhmmss(jamGrb + m / 60);

    return KastnerResult(
      mode: inp.mode,
      namaBulan: kBulanHijri[inp.blnH - 1],
      thnH: inp.thnH,
      lokasi: lokasiUntukJudul(obs.name),
      masehi: masehi,
      sunsetStr: hhmmss(jamGrb),
      menit: menit,
      dm: dmList,
      twSipil: twSipil,
      twNaut: twNaut,
      twAstro: twAstro,
      firstStr: [
        for (var k = 0; k < 3; k++) firstMin[k] >= 0 ? jam(firstMin[k]) : '-'
      ],
      maxStr: [
        for (var k = 0; k < 3; k++)
          maxDm[k] >= 0 && maxMin[k] >= 0 ? jam(maxMin[k]) : '-'
      ],
    );
  }
}
