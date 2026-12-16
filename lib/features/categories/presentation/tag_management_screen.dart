import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/tag_repository.dart';
import 'category_provider.dart';

class TagManagementScreen extends ConsumerWidget {
  const TagManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Tag')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTagDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tags) {
          if (tags.isEmpty) {
            return const EmptyState(
              icon: Icons.label_outline,
              title: 'Belum ada tag',
              subtitle: 'Tag membantu mengelompokkan transaksi '
                  'lintas kategori.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: tags.length,
            itemBuilder: (_, i) => _TagTile(tag: tags[i]),
          );
        },
      ),
    );
  }
}

/// Dialog tambah / edit tag (top-level agar bisa dipakai dari widget mana pun).
Future<void> _showTagDialog(
  BuildContext context,
  WidgetRef ref, {
  Tag? existing,
}) async {
  final ctrl = TextEditingController(text: existing?.name ?? '');

  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(existing == null ? 'Tag Baru' : 'Edit Tag'),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLength: 32,
        decoration: const InputDecoration(labelText: 'Nama tag'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final t = ctrl.text.trim();
            if (t.isEmpty) return;
            Navigator.pop(ctx, t);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  ctrl.dispose();

  if (result == null) return;

  try {
    final repo = ref.read(tagRepositoryProvider);
    if (existing == null) {
      final ws = ref.read(sessionProvider).activeWorkspace;
      if (ws == null) return;
      await repo.create(workspaceId: ws.id, name: result);
    } else {
      await repo.update(id: existing.id, name: result);
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}

class _TagTile extends ConsumerWidget {
  final Tag tag;
  const _TagTile({required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.label_outline),
        title: Text(tag.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showTagDialog(context, ref, existing: tag),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref.read(tagRepositoryProvider).delete(tag.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
