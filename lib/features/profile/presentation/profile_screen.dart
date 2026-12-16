import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
import 'auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final initial = profile.displayName.trim().isEmpty
        ? '?'
        : profile.displayName.trim().characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(initial, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              profile.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 24),

          // --- P3: menu akun, kategori, tag ---
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Akun Keuangan'),
                  subtitle: const Text('Kelola akun & saldo awal'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.accounts),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Kategori'),
                  subtitle:
                      const Text('Atur kategori pemasukan & pengeluaran'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.categories),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: const Text('Tag'),
                  subtitle: const Text('Kelola label transaksi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.tags),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),

          _BiometricTile(profileId: profile.id),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Kunci Aplikasi'),
            subtitle: const Text('Minta PIN saat dibuka kembali'),
            onTap: () {
              ref.read(authStateProvider.notifier).lock();
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Keluar & Lupakan Profil',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Data tetap tersimpan di device'),
            onTap: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text(
          'Anda harus memasukkan PIN lagi untuk masuk. '
          'Data keuangan TIDAK dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authStateProvider.notifier).logoutAndForget();
    }
  }
}

class _BiometricTile extends ConsumerStatefulWidget {
  final String profileId;
  const _BiometricTile({required this.profileId});

  @override
  ConsumerState<_BiometricTile> createState() => _BiometricTileState();
}

class _BiometricTileState extends ConsumerState<_BiometricTile> {
  bool _enabled = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await ref
        .read(secureStorageProvider)
        .isBiometricEnabled(widget.profileId);
    if (!mounted) return;
    setState(() {
      _enabled = v;
      _loaded = true;
    });
  }

  Future<void> _toggle(bool value) async {
    final bio = ref.read(biometricServiceProvider);

    if (!await bio.isAvailable()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometrik tidak tersedia di device'),
          ),
        );
      }
      return;
    }

    if (value) {
      final ok = await bio.authenticate(
        reason: 'Konfirmasi aktifkan biometrik',
      );
      if (!ok) return;
    }

    await ref
        .read(secureStorageProvider)
        .setBiometricEnabled(widget.profileId, value);
    if (mounted) setState(() => _enabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: const Text('Biometrik'),
      subtitle: const Text('Buka dengan sidik jari / Face ID'),
      value: _enabled,
      onChanged: _loaded ? _toggle : null,
    );
  }
}
