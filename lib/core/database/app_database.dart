import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Import tabel
import 'tables/app_profiles.dart';
import 'tables/workspaces.dart';

// Bagian yang akan di-generate oleh build_runner.
// File app_database.g.dart belum ada sampai kita jalankan build_runner:
//   dart run build_runner build --delete-conflicting-outputs
part 'app_database.g.dart';

/// Database utama MoneyTrack.
///
/// Semua akses database HARUS lewat instance AppDatabase ini
/// (di-inject via Riverpod di Langkah 6).
@DriftDatabase(tables: [AppProfiles, Workspaces])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Konstruktor untuk testing dengan database in-memory.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  /// Strategi migrasi.
  /// Setiap kali tabel berubah di pertemuan berikutnya,
  /// bump `schemaVersion` dan tambahkan langkah di `onUpgrade`.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Aktifkan foreign key di setiap koneksi
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (m, from, to) async {
          // Belum ada migrasi — masih versi 1
        },
        beforeOpen: (details) async {
          // Selalu pastikan foreign_key menyala (juga saat DB sudah ada)
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

/// Membuka koneksi SQLite dari file di direktori privat aplikasi.
///
/// - `LazyDatabase` = koneksi dibuka saat pertama dibutuhkan (bukan saat konstruktor)
/// - `NativeDatabase.createInBackground` = query dijalankan di isolate terpisah
///   sehingga UI tidak freeze untuk query berat.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'moneytrack.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}
