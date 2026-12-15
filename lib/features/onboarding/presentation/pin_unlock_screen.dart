import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/auth_provider.dart';
import '../../profile/presentation/auth_state.dart';

class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  final _pinCtrl = TextEditingController();
  bool _verifying = false;
  String? _error;
  int _failedAttempts = 0;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  Future<void> _tryBiometric() async {
    final authState = ref.read(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );
    if (profile == null) return;

    final storage = ref.read(secureStorageProvider);
    final biometricOn = await storage.isBiometricEnabled(profile.id);
    if (!biometricOn) return;

    final bio = ref.read(biometricServiceProvider);
    if (!await bio.isAvailable()) return;

    final ok = await bio.authenticate(
      reason: 'Buka MoneyTrack untuk ${profile.displayName}',
    );
    if (ok) {
      await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
    }
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final authState = ref.read(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );
    if (profile == null) return;

    setState(() {
      _verifying = true;
      _error = null;
    });

    try {
      final ok = await ref
          .read(profileRepositoryProvider)
          .verifyPin(profile.id, _pinCtrl.text);

      if (!ok) {
        _failedAttempts++;
        if (mounted) {
          setState(() {
            _error = 'PIN salah (percobaan ke-$_failedAttempts)';
            _verifying = false;
            _pinCtrl.clear();
          });
        }
        // Rate limit: setelah 5 kali, disable 30 detik
        if (_failedAttempts >= 5) {
          if (mounted) {
            setState(() {
              _error = 'Terlalu banyak percobaan. Tunggu 30 detik.';
              _verifying = true;
            });
          }
          await Future.delayed(const Duration(seconds: 30));
          if (mounted) {
            _failedAttempts = 0;
            setState(() => _verifying = false);
          }
        }
        return;
      }

      await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
      // Router akan auto-redirect
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _verifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final profile = authState.maybeWhen(
      data: (s) => s is AuthNeedsPin ? s.profile : null,
      orElse: () => null,
    );

    if (profile == null) {
      // Akan di-redirect router — tampilkan loading saja
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.lock_outline,
                  size: 64, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Halo, ${profile.displayName}',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masukkan PIN untuk melanjutkan',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                autofocus: true,
                enabled: !_verifying,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 12),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: ''),
                onSubmitted: (_) => _verify(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _verifying ? null : _verify,
                child: _verifying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Buka'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
