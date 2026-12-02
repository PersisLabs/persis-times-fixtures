// SALINAN dari aplikasi PERSIS TIMES: lib/pages/gerhana_page/services/lunar_eclipse_map_service.dart
// Satu-satunya perubahan: `package:latlong2` diganti shim LatLng minimal (lihat akhir file).
import 'dart:math';
import 'package:persis_times/persis_times.dart';

/// Hasil satu lingkaran kontak, siap dirender.
class ContactCircle {
  final String key; // 'p1','u1','u2','mx','u3','u4','p4'
  final List<LatLng> points;
  ContactCircle(this.key, this.points);
}

class LunarEclipseMapService {
  final MoonCalculator mc = MoonCalculator();
  final DynamicalTime dtCalc = DynamicalTime();

  static const List<String> contactKeys = [
    'p1',
    'u1',
    'u2',
    'mx',
    'u3',
    'u4',
    'p4'
  ];

  /// [getJdUT] mengambil nilai JD (UT) untuk tiap key kontak dari record eclipse.
  /// Contoh pemanggilan: getJdUT: (k) => switch(k){
  ///   'p1' => e.p1, 'u1' => e.u1, 'u2' => e.u2, 'mx' => e.mx,
  ///   'u3' => e.u3, 'u4' => e.u4, 'p4' => e.p4, _ => null };
  List<ContactCircle> buildContactCircles(
      double? Function(String key) getJdUT) {
    final result = <ContactCircle>[];
    for (final key in contactKeys) {
      final jdUT = getJdUT(key);
      if (jdUT == null || jdUT.isNaN || jdUT.isInfinite) continue;
      final circle = _contactCircle(jdUT);
      if (circle != null) result.add(ContactCircle(key, circle));
    }
    return result;
  }

  List<LatLng>? _contactCircle(double jdUT) {
    final deltaT = dtCalc.deltaT(jdUT);
    final jde = jdUT + deltaT / 86400.0;

    final ra = mc.moonGeocentricRightAscension(jde, deltaT);
    final dec = mc.moonGeocentricDeclination(jde, deltaT);
    final hp = mc.moonEquatorialHorizontalParallax(jde, deltaT);
    final gast = mc.sn.greenwichApparentSiderialTime(jde, deltaT);

    final subLat = dec;
    double subLon = ra - gast;
    subLon = ((subLon + 180) % 360 + 360) % 360 - 180;

    // Standard altitude bulan (sama formulanya dg moonTransitRiseSet)
    final h0 = -(34 / 60) + 0.7275 * hp;
    final rho = 90 - h0; // jari-jari sudut lingkaran kontak

    // NAIKKAN RESOLUSI: 720 titik (1 titik tiap 0.5°) supaya kurva lebih halus
    // saat dirender di GoogleMap dengan zoom tinggi.
    return _generateSphericalCircle(subLat, subLon, rho, steps: 720);
  }

  List<LatLng> _generateSphericalCircle(
      double latDeg, double lonDeg, double rhoDeg,
      {int steps = 360}) {
    final lat0 = latDeg * pi / 180;
    final lon0 = lonDeg * pi / 180;
    final rho = rhoDeg * pi / 180;
    final pts = <LatLng>[];

    for (int i = 0; i <= steps; i++) {
      final bearing = (i * 360 / steps) * pi / 180;
      final lat =
          asin(sin(lat0) * cos(rho) + cos(lat0) * sin(rho) * cos(bearing));
      final lon = lon0 +
          atan2(sin(bearing) * sin(rho) * cos(lat0),
              cos(rho) - sin(lat0) * sin(lat));
      double lonOut = lon * 180 / pi;
      lonOut = ((lonOut + 540) % 360) - 180;
      pts.add(LatLng(lat * 180 / pi, lonOut));
    }
    return pts;
  }

  /// Pecah polyline di garis 180° BT/BB agar tidak ada garis horizontal
  /// yang salah melintasi peta (flutter_map tidak auto-wrap).
  /// Dipertahankan untuk kompatibilitas mundur / penggunaan lain;
  /// LunarEclipseMapPage (GoogleMap) kini memakai unwrap kontinu sendiri.
  static List<List<LatLng>> splitAtAntimeridian(List<LatLng> circle) {
    final segments = <List<LatLng>>[];
    var current = <LatLng>[circle.first];
    for (int i = 1; i < circle.length; i++) {
      if ((circle[i].longitude - circle[i - 1].longitude).abs() > 180) {
        segments.add(current);
        current = <LatLng>[];
      }
      current.add(circle[i]);
    }
    segments.add(current);
    return segments;
  }
}

class LatLng {
  final double latitude, longitude;
  const LatLng(this.latitude, this.longitude);
  Map<String, double> toJson() => {'lat': latitude, 'lon': longitude};
}
