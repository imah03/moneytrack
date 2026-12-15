# MoneyTrack — Pertemuan 1

## Cara pakai
1. Buat proyek dasar (sekali saja):
   flutter create --org com.moneytrack --project-name moneytrack --platforms=android,ios,web moneytrack
2. Salin isi folder ini ke dalam folder `moneytrack` hasil `flutter create`
   (timpa `pubspec.yaml`, `analysis_options.yaml`, `lib/`, dan `test/`).
3. Jalankan:
   cd moneytrack
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter analyze
   flutter run -d chrome            # cek 5 tab + tema
   flutter run -d emulator-5554     # untuk smoke test database (Android)

## Smoke test database
Drift native tidak jalan di Chrome. Untuk smoke test: ganti builder route Home di
`lib/app/router/app_router.dart` ke `DbSmokeTestScreen()` (lihat komentar di file),
jalankan di emulator Android, tekan "Jalankan Test".
