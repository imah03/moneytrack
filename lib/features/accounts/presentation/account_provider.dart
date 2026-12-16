import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/account_repository.dart';

/// Stream akun aktif di workspace aktif.
final accountsProvider = StreamProvider.autoDispose<List<Account>>((ref) {
  final workspace =
      ref.watch(sessionProvider.select((s) => s.activeWorkspace));
  if (workspace == null) return Stream.value(const <Account>[]);
  return ref.read(accountRepositoryProvider).watchActive(workspace.id);
});
