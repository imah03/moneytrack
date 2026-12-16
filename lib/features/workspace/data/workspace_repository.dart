import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/seed.dart';

class WorkspaceException implements Exception {
  final String message;
  WorkspaceException(this.message);

  @override
  String toString() => message;
}

class WorkspaceRepository {
  final AppDatabase _db;
  WorkspaceRepository(this._db);

  /// Membuat workspace baru + owner sebagai member + seed kategori bawaan.
  ///
  /// Atomic transaction: jika salah satu gagal, semua di-rollback.
  Future<Workspace> createWorkspace({
    required String name,
    required String type, // 'personal' | 'family'
    required String ownerProfileId,
  }) async {
    if (name.trim().isEmpty) {
      throw WorkspaceException('Nama workspace tidak boleh kosong');
    }
    if (type != 'personal' && type != 'family') {
      throw WorkspaceException('Tipe workspace tidak valid');
    }

    final id = const Uuid().v4();

    await _db.transaction(() async {
      await _db.into(_db.workspaces).insert(
            WorkspacesCompanion.insert(
              id: id,
              name: name.trim(),
              type: type,
              ownerProfileId: ownerProfileId,
              createdAt: DateTime.now(),
            ),
          );

      await _db.into(_db.workspaceMembers).insert(
            WorkspaceMembersCompanion.insert(
              workspaceId: id,
              profileId: ownerProfileId,
              role: 'owner',
              joinedAt: DateTime.now(),
            ),
          );

      // TAMBAHAN P3: seed kategori bawaan (di dalam transaksi)
      await seedDefaultCategories(_db, id);
    });

    return (_db.select(_db.workspaces)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  /// Semua workspace yang bisa diakses profil ini.
  Future<List<Workspace>> forProfile(String profileId) async {
    final query = _db.select(_db.workspaces).join([
      innerJoin(
        _db.workspaceMembers,
        _db.workspaceMembers.workspaceId.equalsExp(_db.workspaces.id),
      ),
    ])
      ..where(_db.workspaceMembers.profileId.equals(profileId) &
          _db.workspaceMembers.status.equals('active'))
      ..orderBy([OrderingTerm.asc(_db.workspaces.createdAt)]);

    final rows = await query.get();
    return rows.map((r) => r.readTable(_db.workspaces)).toList();
  }

  /// Cek role user di workspace.
  Future<String?> roleOf(String workspaceId, String profileId) async {
    final row = await (_db.select(_db.workspaceMembers)
          ..where((t) =>
              t.workspaceId.equals(workspaceId) &
              t.profileId.equals(profileId)))
        .getSingleOrNull();
    return row?.role;
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(ref.read(appDatabaseProvider));
});
