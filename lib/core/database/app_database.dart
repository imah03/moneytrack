import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Import tabel
import 'tables/accounts.dart';
import 'tables/app_profiles.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';
import 'tables/workspace_members.dart';
import 'tables/workspaces.dart';

// Bagian yang akan di-generate oleh build_runner.
//   dart run build_runner build --delete-conflicting-outputs
part 'app_database.g.dart';

/// Database utama MoneyTrack.
///
/// Semua akses database HARUS lewat instance AppDatabase ini
/// (di-inject via Riverpod).
@DriftDatabase(
  tables: [
    AppProfiles,
    Workspaces,
    WorkspaceMembers,
    Accounts,
    Categories,
    Tags,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Konstruktor untuk testing dengan database in-memory.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  /// Strategi migrasi.
  /// Setiap kali tabel berubah, bump `schemaVersion` dan tambahkan
  /// langkah di `onUpgrade`.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Aktifkan foreign key di setiap koneksi
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (m, from, to) async {
          // Migrasi bertahap. JANGAN pernah dropAll di sini.
          if (from < 2) {
            await m.createTable(workspaceMembers);
          }
          if (from < 3) {
            await m.createTable(accounts);
            await m.createTable(categories);
            await m.createTable(tags);
            // Workspace lama (dari P2) di-seed kategorinya secara lazy
            // saat halaman kategori pertama kali dibuka.
          }
          // nanti pertemuan 4: if (from < 4) { ... }
        },
        beforeOpen: (details) async {
          // Selalu pastikan foreign_key menyala (juga saat DB sudah ada)
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

/// Membuka koneksi SQLite dari file di direktori privat aplikasi.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'moneytrack.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}