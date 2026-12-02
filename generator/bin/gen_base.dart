import 'package:persis_times/persis_times.dart';
import 'package:persis_times_parity/fixture.dart';

void main(List<String> argv) {
  final jd = JulianDay();
  final dt = DynamicalTime();
  final mf = MathFunction();
  final cases = <Map<String, Object?>>[];

  final dates = [
    [1, 1, -1000], [15, 10, 1582], [4, 10, 1582], [1, 1, 1900], [17, 8, 1945],
    [1, 1, 2000], [29, 2, 2024], [20, 3, 2025], [2, 12, 2026], [31, 12, 2100], [1, 6, 3500],
  ];
  for (final d in dates) {
    for (final jam in [0.0, 12.5, 23.99]) {
      cases.add(kase('kmjd', [d[0], d[1], d[2], jam, 7.0], () => jd.kmjd(d[0], d[1], d[2], jam, 7.0)));
    }
  }
  final jds = [0.0, 1721423.5, 2299160.5, 2415020.0, 2451545.0, 2460000.25, 2461376.7, 2488069.5, 2817151.5];
  final optsKm = ['', 'TGLM', 'BLNM', 'THNM', 'NMBLNM', 'NMHRM', 'THNMHYNS', 'THNMAYNS', 'JAMDES', 'FRACDAY'];
  for (final j in jds) {
    for (final o in optsKm) {
      cases.add(kase('jdkm', [j, 7.0, o], () => jd.jdkm(j, 7.0, o)));
    }
    cases.add(kase('deltaT', [j], () => dt.deltaT(j)));
    cases.add(kase('deltaT2', [j], () => dt.deltaT2(j)));
    for (final e in [1, 2]) {
      for (final l in [1, 2, 3, 4]) {
        for (final o in ['', 'HRH', 'TGLH', 'BLNH', 'NMBLNH', 'THNH']) {
          cases.add(kase('jdkh', [j, 7.0, e, l, o], () => jd.jdkh(j, 7.0, e, l, o)));
        }
      }
    }
  }
  for (final h in [[1, 1, 1], [1, 9, 1447], [29, 12, 1450], [10, 3, 1500]]) {
    for (final l in [1, 2, 3, 4]) {
      cases.add(kase('khcjdn', [h[0], h[1], h[2], 2, l], () => jd.khcjdn(h[0], h[1], h[2], 2, l)));
    }
  }
  for (final c in [1948440, 2460000, 2461377]) {
    for (final o in [' ', 'TGLH', 'BLNH', 'THNH', 'NMBLNH', 'NMHRH', 'PASARAN']) {
      cases.add(kase('cjdnkh', [c, o], () => jd.cjdnkh(c, optResult: o)));
    }
  }

  final vals = [0.0, 0.5, -0.5, 12.999999, 23.9999999, -7.25, 106.8456, -6.1754, 359.99999, 1.0049999];
  for (final v in vals) {
    for (final o in ['HH:MM:SS', 'HHMMSS', 'MMSS', 'HH:MM']) {
      cases.add(kase('dhhms', [v, o, 2, '+-'], () => mf.dhhms(v, optResult: o, secDecPlaces: 2, posNegSign: '+-')));
    }
    cases.add(kase('dhhm', [v, 'HH:MM', 0, ''], () => mf.dhhm(v)));
    cases.add(kase('dhhm', [v, 'HHMM', 1, '+-'], () => mf.dhhm(v, optResult: 'HHMM', minDecPlaces: 1, posNegSign: '+-')));
    for (final o in ['', 'DDMMSS', 'DDDMMSS', '[D]', '[M]', '[S]', 'D', 'MSS', 'DMS', 'SS']) {
      for (final p in ['', '+/-', 'B', 'L', 'LON', 'LAT']) {
        cases.add(kase('dddms', [v, o, 2, p], () => mf.dddms(v, optResult: o, sdp: 2, posNegSign: p)));
      }
    }
    for (final o in ['DDMMSS', 'MMSS', 'SS', 'BBBT', 'LULS']) {
      cases.add(kase('dddms2', [v, o, 2, '+-'], () => mf.dddms2(v, optResult: o, sdp: 2, posNegSign: '+-')));
    }
    cases.add(kase('roundTo', [v, 3], () => mf.roundTo(v, place: 3)));
    cases.add(kase('mod', [v * 1000, 360.0], () => mf.mod(v * 1000, 360.0)));
    cases.add(kase('trunc', [v, 3], () => mf.trunc(v, 3)));
    cases.add(kase('roundUp', [v, 2], () => mf.roundUp(v, 2)));
  }
  for (final o in [0, 1, 2, 3, 4]) {
    cases.add(kase('interp5', [1.0, 2.5, 4.75, 7.5, 11.0, o], () => mf.interp5(1.0, 2.5, 4.75, 7.5, 11.0, o)));
    cases.add(kase('interp5Angle', [350.0, 355.5, 1.25, 7.5, 13.0, o], () => mf.interp5Angle(350.0, 355.5, 1.25, 7.5, 13.0, o)));
  }

  writeFixture(argv, 'base', cases);
}
