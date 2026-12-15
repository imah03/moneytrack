import 'package:drift/drift.dart';

/// Keanggotaan profil di sebuah workspace.
/// Blueprint §9: workspace_id, profile_id, role, status.
///
/// - role: 'owner' | 'member' | 'viewer'
/// - status: 'active' | 'inactive'
///
/// Primary key gabungan (workspaceId, profileId) memastikan
/// satu profil hanya bisa jadi member sekali per workspace.
class WorkspaceMembers extends Table {
  TextColumn get workspaceId => text()();
  TextColumn get profileId => text()();
  TextColumn get role => text()();
  TextColumn get status =>
      text().withDefault(const Constant('active'))();
  DateTimeColumn get joinedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {workspaceId, profileId};
}
