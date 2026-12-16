import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

/// Daftar workspace milik profil yang sedang login.
final profileWorkspacesProvider = FutureProvider<List<Workspace>>((ref) async {
  final profile = ref.watch(sessionProvider.select((s) => s.activeProfile));
  if (profile == null) return <Workspace>[];
  return ref.read(workspaceRepositoryProvider).forProfile(profile.id);
});

/// Tombol di AppBar: tampilkan workspace aktif + menu ganti workspace.
class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionProvider.select((s) => s.activeWorkspace));
    final workspacesAsync = ref.watch(profileWorkspacesProvider);

    if (active == null) return const SizedBox.shrink();

    return PopupMenuButton<Workspace>(
      tooltip: 'Ganti workspace',
      onSelected: (ws) =>
          ref.read(authStateProvider.notifier).switchWorkspace(ws),
      itemBuilder: (_) {
        final list = workspacesAsync.maybeWhen(
          data: (l) => l,
          orElse: () => <Workspace>[],
        );
        return list
            .map(
              (ws) => PopupMenuItem<Workspace>(
                value: ws,
                child: Row(
                  children: [
                    Icon(
                      ws.type == 'family'
                          ? Icons.family_restroom
                          : Icons.person,
                    ),
                    const SizedBox(width: 8),
                    Text(ws.name),
                    if (ws.id == active.id) ...[
                      const Spacer(),
                      const Icon(Icons.check, size: 18),
                    ],
                  ],
                ),
              ),
            )
            .toList();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(active.name),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
