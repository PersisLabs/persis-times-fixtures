// EKSTRAK dari aplikasi PERSIS TIMES: lib/pages/lainnya_page/moon_phase_page.dart
// (class MoonPhaseEvent + _computeYearEvents, field state jadi top-level).
import 'package:persis_times/persis_times.dart';

class MoonPhaseEvent {
  final DateTime date;
  final double hour; // jam desimal lokal
  final int kind; // 1=New Moon, 2=First Quarter, 3=Full Moon, 4=Last Quarter

  const MoonPhaseEvent({
    required this.date,
    required this.hour,
    required this.kind,
  });
}

final MoonFunction _mf = MoonFunction();
final JulianDay _jd = JulianDay();
final DynamicalTime _dt = DynamicalTime();
const double _synodicMonth = 29.530588861;
const double _jde2000NewMoon = 2451550.09766;

List<MoonPhaseEvent> _computeYearEvents(int year, double tmZn) {
  final events = <MoonPhaseEvent>[];

  final jdYearStart = _jd.kmjd(1, 1, year, 0, tmZn);
  final kApprox = (jdYearStart - _jde2000NewMoon) / _synodicMonth;
  final kStart = kApprox.floor() - 1;

  // ~15 lunasi cukup untuk menutupi 1 tahun penuh + buffer
  for (int i = 0; i <= 14; i++) {
    final k = kStart + i;
    for (int kind = 1; kind <= 4; kind++) {
      final jde = _mf.moonPhasesModified(k + 17050, 0, kind);
      final deltaTApprox = _dt.deltaT(jde);
      final jdUT = jde - deltaTApprox / 86400.0;

      final thn = int.tryParse(_jd.jdkm(jdUT, tmZn, 'THN'));
      if (thn == null || thn != year) continue;

      final bln = int.tryParse(_jd.jdkm(jdUT, tmZn, 'BLN')) ?? 1;
      final tgl = int.tryParse(_jd.jdkm(jdUT, tmZn, 'TGL')) ?? 1;
      final jam = double.tryParse(_jd.jdkm(jdUT, tmZn, 'JAMDES')) ?? 0;

      events.add(MoonPhaseEvent(
        date: DateTime(thn, bln, tgl),
        hour: jam,
        kind: kind,
      ));
    }
  }

  events.sort((a, b) {
    final cmp = a.date.compareTo(b.date);
    if (cmp != 0) return cmp;
    return a.hour.compareTo(b.hour);
  });

  return events;
}

List<MoonPhaseEvent> computeYearEvents(int y, double tz) =>
    _computeYearEvents(y, tz);
