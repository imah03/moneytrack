import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

/// Daftar workspace milik profil aktif (untuk switcher).
///
/// Ikut me-refresh saat workspace aktif berubah, jadi workspace yang baru
/// dibuat langsung muncul di daftar.
final profileWorkspacesProvider =
    FutureProvider.autoDispose<List<Workspace>>((ref) async {
  final profile = ref.watch(sessionProvider.select((s) => s.activeProfile));
  ref.watch(sessionProvider.select((s) => s.activeWorkspace?.id));
  if (profile == null) return const [];
  return ref.read(workspaceRepositoryProvider).forProfile(profile.id);
});

/// Tombol di AppBar: tampilkan workspace aktif, ganti workspace, atau
/// tambah workspace baru (Tugas 2).
class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  /// Nilai khusus untuk item "Tambah Workspace" di popup menu.
  static const _addValue = '__add_workspace__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionProvider).activeWorkspace;
    // ref.watch hanya boleh di build, jadi daftar dibaca di sini
    // lalu dipakai di itemBuilder.
    final workspacesAsync = ref.watch(profileWorkspacesProvider);

    if (active == null) return const SizedBox.shrink();

    return PopupMenuButton<Object>(
      tooltip: 'Ganti workspace',
      onSelected: (value) async {
        if (value is Workspace) {
          await ref.read(authStateProvider.notifier).switchWorkspace(value);
        } else if (value == _addValue) {
          await _addWorkspace(context, ref);
        }
      },
      itemBuilder: (_) {
        final items = workspacesAsync.maybeWhen(
          data: (list) => list
              .map<PopupMenuEntry<Object>>(
                (ws) => PopupMenuItem<Object>(
                  value: ws,
                  child: Row(
                    children: [
                      Icon(ws.type == 'family'
                          ? Icons.family_restroom
                          : Icons.person),
                      const SizedBox(width: 8),
                      Flexible(child: Text(ws.name)),
                      if (ws.id == active.id) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.check, size: 18),
                      ],
                    ],
                  ),
                ),
              )
              .toList(),
          orElse: () => <PopupMenuEntry<Object>>[],
        );

        return [
          ...items,
          const PopupMenuDivider(),
          const PopupMenuItem<Object>(
            value: _addValue,
            child: Row(
              children: [
                Icon(Icons.add),
                SizedBox(width: 8),
                Text('Tambah Workspace'),
              ],
            ),
          ),
        ];
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active.type == 'family'
                ? Icons.family_restroom
                : Icons.person),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                active.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Future<void> _addWorkspace(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<({String name, String type})>(
      context: context,
      builder: (_) => const _AddWorkspaceDialog(),
    );
    if (result == null) return;

    try {
      // Otomatis menjadi workspace aktif setelah dibuat.
      await ref.read(authStateProvider.notifier).createWorkspaceAndSelect(
            name: result.name,
            type: result.type,
          );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class _AddWorkspaceDialog extends StatefulWidget {
  const _AddWorkspaceDialog();

  @override
  State<_AddWorkspaceDialog> createState() => _AddWorkspaceDialogState();
}

class _AddWorkspaceDialogState extends State<_AddWorkspaceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _type = 'personal';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, (name: _nameCtrl.text.trim(), type: _type));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Workspace'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtrl,
              autofocus: true,
              maxLength: 32,
              decoration: const InputDecoration(
                labelText: 'Nama workspace',
                hintText: 'Contoh: Usaha Kecil',
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Nama wajib diisi';
                if (t.length < 2) return 'Minimal 2 karakter';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'personal',
                  label: Text('Pribadi'),
                  icon: Icon(Icons.person_outline),
                ),
                ButtonSegment(
                  value: 'family',
                  label: Text('Keluarga'),
                  icon: Icon(Icons.family_restroom),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Buat')),
      ],
    );
  }
}
