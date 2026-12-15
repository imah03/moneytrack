import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Screen SEMENTARA untuk membuktikan DB berfungsi.
/// Hapus di pertemuan berikutnya setelah ada profile screen asli.
///
/// Catatan: Drift versi native (dart:ffi) TIDAK jalan di Chrome/web.
/// Jalankan smoke test ini di emulator Android / iOS Simulator.
class DbSmokeTestScreen extends ConsumerStatefulWidget {
  const DbSmokeTestScreen({super.key});

  @override
  ConsumerState<DbSmokeTestScreen> createState() => _DbSmokeTestScreenState();
}

class _DbSmokeTestScreenState extends ConsumerState<DbSmokeTestScreen> {
  String _log = 'Tekan tombol untuk mulai test…';

  Future<void> _runTest() async {
    final db = ref.read(appDatabaseProvider);
    final buffer = StringBuffer();

    try {
      buffer.writeln('1. Database terbuka ✓');

      // Insert profile
      final profileId = const Uuid().v4();
      await db.into(db.appProfiles).insert(
            AppProfilesCompanion.insert(
              id: profileId,
              displayName: 'Test User',
              createdAt: DateTime.now(),
            ),
          );
      buffer.writeln('2. Insert profile ✓ ($profileId)');

      // Insert workspace
      final wsId = const Uuid().v4();
      await db.into(db.workspaces).insert(
            WorkspacesCompanion.insert(
              id: wsId,
              name: 'Personal',
              type: 'personal',
              ownerProfileId: profileId,
              createdAt: DateTime.now(),
            ),
          );
      buffer.writeln('3. Insert workspace ✓');

      // Query
      final profiles = await db.select(db.appProfiles).get();
      final workspaces = await db.select(db.workspaces).get();
      buffer.writeln('4. Query ✓ — ${profiles.length} profile, '
          '${workspaces.length} workspace');

      // Stream (reactive)
      final streamCount = await db.select(db.appProfiles).watch().first;
      buffer.writeln('5. Reactive stream ✓ — ${streamCount.length} rows');

      buffer.writeln('\n✅ SEMUA TEST PASSED');

      // Cleanup supaya bisa test ulang
      await db.delete(db.workspaces).go();
      await db.delete(db.appProfiles).go();
      buffer.writeln('6. Cleanup ✓');
    } catch (e, st) {
      buffer.writeln('\n❌ ERROR: $e');
      buffer.writeln(st.toString().split('\n').take(3).join('\n'));
    }

    if (mounted) setState(() => _log = buffer.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Smoke Test')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test ini akan insert 1 profile + 1 workspace, '
              'query balik, lalu hapus lagi.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _runTest,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Jalankan Test'),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _log,
                    style: const TextStyle(
                      color: Color(0xFF22D3EE),
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
