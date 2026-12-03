# persis-times-fixtures

Fixture uji paritas lintas bahasa untuk port library hisab **PERSIS TIMES** (Dewan Hisab dan Rukyat PP Persatuan
Islam). Semua kasus dihasilkan dengan menjalankan package Dart asli
[`persis_times`](https://pub.dev/packages/persis_times), jadi setiap port (JS/TS, JVM, PHP, Go, Rust, ...) diuji
terhadap acuan yang sama.

| Versi `persis_times` | Kasus | Area |
|---|---|---|
| 1.0.47 | 16.073 | `base`, `astro`, `meeus`, `salat`, `hisab`, `lunar`, `solar`, `extras` |

Port yang sudah memakai fixture ini:

| Bahasa | Repo | Status |
|---|---|---|
| JavaScript/TypeScript | [PersisLabs/falak-libs](https://github.com/PersisLabs/falak-libs/tree/main/packages/persis-times) (`@persislabs/persis-times`) | lolos semua area |
| PHP 8.2+ | [PersisLabs/persis-times-php](https://github.com/PersisLabs/persis-times-php) (`persislabs/persis-times`) | lolos semua area |
| Java 17+ (Kotlin, Android) | [PersisLabs/persis-times-java](https://github.com/PersisLabs/persis-times-java) (`io.github.persislabs:persis-times`) | lolos semua area |
| Go 1.26+ | [PersisLabs/persis-times-go](https://github.com/PersisLabs/persis-times-go) (`github.com/PersisLabs/persis-times-go`) | lolos semua area |
| Rust 1.85+ | [PersisLabs/persis-times-rust](https://github.com/PersisLabs/persis-times-rust) (`persis-times`) | lolos semua area |
| Dart 3.8+ / Flutter (pelengkap `persis_times`) | [PersisLabs/persis-times-dart](https://github.com/PersisLabs/persis-times-dart) (`persislabs_persis_times`) | lolos `extras` |

## Mengambil fixture

Setiap rilis (tag `v<versi-persis_times>`) memuat dua aset:

- `persis-times-fixtures-v1.0.47.tar.gz`: `manifest.json` dan `<area>.json` langsung di akar arsip (tanpa folder)
- `SHA256SUMS`: checksum tarball dan setiap file JSON

```bash
V=v1.0.47
curl -fsSLO "https://github.com/PersisLabs/persis-times-fixtures/releases/download/$V/persis-times-fixtures-$V.tar.gz"
mkdir -p fixtures && tar -xzf "persis-times-fixtures-$V.tar.gz" -C fixtures
```

Pin versi **dan** sha256 tarball di repo port, lalu verifikasi checksum sebelum mengekstrak. Tarball dibangun
reproducible (urutan nama, mtime 0, gzip tanpa nama/waktu).

Bisa juga mengambil satu file lewat tag, misalnya
`https://raw.githubusercontent.com/PersisLabs/persis-times-fixtures/v1.0.47/fixtures/base.json`.

## Format

`manifest.json`:

```json
{
  "schema": 1,
  "source": {"package": "persis_times", "version": "1.0.47", "url": "https://pub.dev/packages/persis_times/versions/1.0.47"},
  "totalCases": 16073,
  "areas": {"base": {"file": "base.json", "cases": 1370}, "...": {}}
}
```

Setiap `<area>.json` berisi array kasus:

```json
{"fn": "kmjd", "args": [1, 1, -1000, 0.0, 7.0], "result": 1355807.2083333333}
```

| Field | Arti |
|---|---|
| `fn` | Fungsi yang dipanggil. Bentuk `<alias>.<method>` berarti method pada instance kelas (tabel alias di bawah); tanpa titik berarti fungsi/service utama area tersebut. |
| `args` | Argumen sesuai urutan di `generator/bin/gen_<area>.dart`. Parameter bernama Dart ditulis berurutan seperti di generator, jadi **generator adalah spesifikasi pemanggilannya**. |
| `result` | Hasil dari Dart, sudah dinormalisasi (lihat di bawah). |

Normalisasi nilai (lihat `generator/lib/fixture.dart`):

- `NaN`, `Infinity`, `-Infinity` ditulis sebagai **string** `"NaN"`, `"Infinity"`, `"-Infinity"`.
- `double` Dart selalu memakai titik desimal (`7.0`), `int` tidak (`7`). Port berbahasa bertipe statis bisa
  memakai ini untuk membedakan `int` dan `double`.
- Objek model ditulis lewat `toJson()`/`toMap()`; enum ditulis sebagai `name`; kunci map selalu string.
- Exception ditulis sebagai `{"error": "<NamaTipeException>"}`. Port cukup memastikan pemanggilan yang sama juga
  gagal; nama tipe tidak perlu sama.

Alias kelas di `fn`:

| Area | Tanpa alias (`fn` polos) | Alias |
|---|---|---|
| `base` | `JulianDay`, `DynamicalTime`, `MathFunction` | – |
| `astro` | – | `nt` `NutationAndObliquity`, `sn` `SunFunction`, `mn` `MoonFunction`, `ml` `MoonLongitude`, `mb` `MoonLatitude`, `md` `MoonDistance` |
| `meeus` | – | `nt` `NutationCalculator`, `sn` `SunCalculator`, `mn` `MoonCalculator` |
| `salat` | – | `pm` `PrayerMethod`, `ws` `WaktuSalat`, `svc` `SalatService`, `cal` `CalendarService`, `sun` `SunService`, `moon` `MoonService` |
| `hisab` | – | `ak` `ArahKiblat`, `qs` `QiblaService`, `hs` `HisabAwalBulanService`, `pv` `PetaVisibilitasService` |
| `lunar` | `LunarEclipseService` | – |
| `solar` | `SolarEclipseService` | – |
| `extras` | – | `ve` visibility_engine, `ks` kastner_calculator, `vc` jarak_safar (Vincenty), `kv` kurva_visib, `hr` hari_raya & ramadan_helper, `mp` moon_phase_events, `le` lunar_eclipse_map_service (semua di `generator/lib/app/`) |

Area `extras` menguji rumus tingkat aplikasi PERSIS TIMES (kriteria Odeh/Yallop/Kastner, peta visibilitas, hari
raya, fase Bulan, dll.) yang tidak ada di package `persis_times`; salinan kodenya ada di `generator/lib/app/`.

## Aturan perbandingan

1. Angka: **toleransi relatif 1e-9**, dengan skala `max(1, |expected|)`. libm tiap OS/runtime bisa beda 1 ULP pada
   `sin`/`cos`/`atan2`; setelah ribuan suku VSOP87D/ELPMPP02 selisihnya tetap sekitar 1e-12.
2. String, boolean, `null`, dan string NaN/Infinity harus sama persis. Karena itu port harus meniru format
   string Dart (misalnya `double.toString()` menghasilkan `2.0`, bukan `2`).
3. Objek: setiap kunci di `result` harus ada dan cocok; kunci tambahan di hasil port boleh.
4. **Nilai degenerate:** `lebar` jalur gerhana Matahari non-sentral (bayangan tidak mengenai Bumi, mis.
   29 April 2014) bernilai sangat besar (~1e17–1e18 km) dan berbeda antar-libm. Anggap cocok bila keduanya
   `|v| > 1e5`.

## Semantik Dart yang wajib ditiru

Agar hasil identik, port harus meniru semantik angka Dart, bukan bahasa tujuannya:

| Dart | Perilaku |
|---|---|
| `a % b` | modulo **Euclidean**: hasil selalu ≥ 0 untuk `b > 0` (beda dengan `%` di Java/Go/Rust/PHP/JS) |
| `a.remainder(b)` | sisa bagi bertanda (sama dengan `%` di Java/Go/Rust/JS, `fmod` di PHP) |
| `x.round()` | pembulatan .5 **menjauhi nol** (beda dengan `Math.round` Java/JS untuk bilangan negatif) |
| `a ~/ b` | pembagian bulat, dipotong ke arah nol |
| `x.toInt()`, `truncate()` | potong ke arah nol |
| `double.toString()` | selalu ada desimal (`2.0`), notasi eksponen di luar 1e-7 … 1e21 |
| `x.toStringAsFixed(n)` | seperti `printf("%.nf")` |
| `NaN.clamp(a, b)` | menghasilkan `b` |
| `DateTime(y, m, d)` | waktu **lokal**; fixture dihasilkan dengan `TZ=UTC` |

Jangan "merapikan" rumus: urutan operasi floating-point harus sama. Jangan memperbaiki bug Dart; paritas lebih
penting, catat kejanggalannya sebagai komentar di port.

## Menghasilkan ulang

Butuh Dart SDK 3.8+ (CI memakai 3.10.8).

```bash
./generate.sh                         # tulis fixtures/*.json dan manifest.json
./generate.sh /tmp/regen              # tulis ke folder lain
cd generator && dart run bin/verify.dart ../fixtures /tmp/regen   # bandingkan dengan toleransi
```

CI menghasilkan ulang semua fixture di Linux pada setiap push dan membandingkannya dengan yang di-commit.

## Versi & rilis

- Tag `v<versi-persis_times>` (mis. `v1.0.47`). Bila fixture berubah tanpa ganti versi Dart (kasus baru,
  perbaikan generator), pakai sufiks revisi: `v1.0.47-r2`.
- Menaikkan versi Dart: ubah `persis_times` di `generator/pubspec.yaml`, jalankan `./generate.sh`, commit, lalu tag.

```bash
git tag v1.0.47 && git push origin v1.0.47
```

## Lisensi

MIT, sama dengan package `persis_times`. Lihat [LICENSE](LICENSE).
