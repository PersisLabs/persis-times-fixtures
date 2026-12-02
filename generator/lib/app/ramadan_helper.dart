// SALINAN VERBATIM dari aplikasi PERSIS TIMES: lib/utils/ramadan_helper.dart
import 'package:persis_times/persis_times.dart';

/// Deteksi Ramadan di sisi aplikasi (library tidak diubah).
///
/// Dipakai untuk Isya berbasis interval (Ummul Qura): 90 menit setelah
/// Magrib, atau 120 menit pada bulan Ramadan. Kalender mengikuti pilihan
/// pengguna: 'mabims' | 'turki' | 'ummulqura'.
///
/// Buat satu instance per proses hitung. Rentang Ramadan per tahun Hijriah
/// disimpan di cache, jadi jadwal sebulan tidak menghitung awal bulan
/// berulang kali.
class RamadanHelper {
  final CalendarService _cal = CalendarService();
  final JulianDay _jd = JulianDay();
  final Map<String, ({int awal, int akhir})> _cache = {};

  double _abq(String key, int blnH, int thnH) {
    switch (key) {
      case 'turki':
        return _cal.abqTurki(blnH, thnH);
      case 'ummulqura':
        return _cal.abqUmmulQura(blnH, thnH);
      default:
        return _cal.abqMabims(blnH, thnH);
    }
  }

  /// CJDN tanggal 1 Ramadan (awal) dan 1 Syawal (akhir, eksklusif).
  ({int awal, int akhir}) _rentang(String key, int thnH) {
    final ck = '$key:$thnH';
    final cached = _cache[ck];
    if (cached != null) return cached;
    final awal = (_abq(key, 9, thnH) + 0.5).floor();
    final akhir = (_abq(key, 10, thnH) + 0.5).floor();
    return _cache[ck] = (awal: awal, akhir: akhir);
  }

  /// Apakah malam setelah Magrib pada tanggal Masehi ini sudah Ramadan?
  /// Hari Hijriah dimulai saat Magrib, jadi Isya pada sore tanggal D
  /// termasuk tanggal Hijriah D+1.
  bool isRamadanMalam(int tgl, int bln, int thn, String key) {
    try {
      final besok = DateTime(thn, bln, tgl).add(const Duration(days: 1));
      final jd = _jd.kmjd(besok.day, besok.month, besok.year);
      final cjdn = (jd + 0.5).floor();
      final thnH = int.parse(
        _jd.cjdnkh(cjdn, hCalE: 2, hCalL: 2, optResult: 'THNH').toString(),
      );
      final r = _rentang(key, thnH);
      return cjdn >= r.awal && cjdn < r.akhir;
    } catch (_) {
      return false;
    }
  }
}
