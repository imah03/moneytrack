# MoneyTrack — Pertemuan 2 (Profil, Workspace & Keamanan)

Lanjutan dari `README_PERTEMUAN1.md`. Salin isi folder ini ke folder proyek `moneytrack`
(timpa `pubspec.yaml`, `lib/`, dan `test/`).

## Langkah menjalankan
```
cd moneytrack
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # wajib: tabel workspace_members baru
flutter analyze
flutter test
flutter run -d emulator-5554       # Drift native TIDAK jalan di Chrome, pakai emulator/HP Android
```

## Setup native (sekali saja — folder android/ dan ios/ dibuat oleh `flutter create`)

**Android — `android/app/src/main/AndroidManifest.xml`**: tambahkan di dalam `<manifest>`,
di atas `<application>`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
```

**Android — `android/app/src/main/kotlin/com/moneytrack/moneytrack/MainActivity.kt`** (ganti isinya):
```kotlin
package com.moneytrack.moneytrack

import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

**iOS — `ios/Runner/Info.plist`**: tambahkan di dalam `<dict>`:
```xml
<key>NSFaceIDUsageDescription</key>
<string>Gunakan Face ID untuk membuka aplikasi MoneyTrack</string>
```

Jika build Android error soal `minSdkVersion`, set `minSdk = 23` di `android/app/build.gradle(.kts)`.

## Isi Pertemuan 2
- Migrasi DB v1 → v2 (`workspace_members`, composite PK)
- `PinHasher` (SHA-256 + salt, verifikasi constant-time), `SecureStorage`, `BiometricService`
- `ProfileRepository`, `WorkspaceRepository` (create workspace + owner = transaksi atomik)
- `AuthState` (sealed class), `SessionNotifier`, `AuthNotifier`, router dengan auth gate
- Onboarding: Splash → Welcome → Create Profile → PIN Setup → PIN Unlock → Create Workspace
- `WorkspaceSwitcher` di AppBar (+ "Tambah Workspace" = Tugas 2), `ProfileScreen` + toggle biometrik
- Test: `test/security/pin_hasher_test.dart`, `test/widget_test.dart`

## Penyesuaian dari teks modul (bug di modul)
1. Router: `/pin-setup` ditambahkan ke rute yang diizinkan saat `AuthNeedsOnboarding`
   (di modul tidak ada, sehingga "Lanjut" di Create Profile terpental balik ke Welcome).
2. Router: saat auth state sedang *reload* (ganti workspace, unlock), nilai lama dipakai dulu
   agar layar tidak berkedip ke Splash dan tab tidak ter-reset.
3. `unlockWithProfile`: workspace dicek dulu sebelum session diubah (tidak berkedip ke Create Workspace).
4. `workspace_switcher.dart`: kode di modul 6.2 ternyata salinan `CreateWorkspaceScreen`,
   jadi switcher ditulis sendiri (+ `profileWorkspacesProvider`, + item "Tambah Workspace").
5. `_BiometricTile` diubah jadi `ConsumerStatefulWidget` (menghindari `(context as Element).markNeedsBuild()`
   dan warning `use_build_context_synchronously`).
6. Import `secure_storage.dart` yang tidak terpakai di `pin_setup_screen.dart` dihapus.
7. `test/widget_test.dart` diganti (tes lama mengharapkan 5 tab langsung, padahal sekarang ada auth gate).
8. Test "timing attack" (Tugas ke modul, tertulis di bagian tugas) dimasukkan ke `pin_hasher_test.dart`.
