import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provider singleton untuk AppDatabase.
///
/// Mengapa Provider (bukan Provider.autoDispose)?
/// - Database harus hidup selama aplikasi aktif — tidak di-dispose
///   saat user pindah screen.
/// - `ref.onDispose` tetap dipanggil saat ProviderScope mati
///   (misal: test teardown) → aman untuk close.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
