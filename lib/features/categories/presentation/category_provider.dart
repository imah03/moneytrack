import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/category_repository.dart';
import '../data/tag_repository.dart';

/// Stream kategori dengan filter opsional by type.
final categoriesProvider =
    StreamProvider.autoDispose.family<List<Category>, String?>((ref, type) {
  final workspace =
      ref.watch(sessionProvider.select((s) => s.activeWorkspace));
  if (workspace == null) return Stream.value(const <Category>[]);
  return ref
      .read(categoryRepositoryProvider)
      .watchByWorkspace(workspace.id, type: type);
});

final tagsProvider = StreamProvider.autoDispose<List<Tag>>((ref) {
  final workspace =
      ref.watch(sessionProvider.select((s) => s.activeWorkspace));
  if (workspace == null) return Stream.value(const <Tag>[]);
  return ref.read(tagRepositoryProvider).watchByWorkspace(workspace.id);
});
