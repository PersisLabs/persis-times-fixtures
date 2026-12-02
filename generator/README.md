# Generator fixture

Proyek Dart yang memanggil package [`persis_times`](https://pub.dev/packages/persis_times) asli dan
mencatat hasilnya sebagai fixture JSON.

- `bin/gen_<area>.dart`: satu generator per area; argumen pertama = folder keluaran (default `../fixtures`)
- `bin/manifest.dart`: tulis `../manifest.json`
- `bin/verify.dart <acuan> <baru>`: bandingkan dua folder fixture dengan toleransi
- `lib/fixture.dart`: helper `kase()`, `norm()`, `writeFixture()`
- `lib/app/`: salinan rumus tingkat aplikasi PERSIS TIMES (bukan bagian package `persis_times`),
  dipakai area `extras`

Jalankan dari root repo: `./generate.sh`.
