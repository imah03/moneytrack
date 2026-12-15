import '../../../core/database/app_database.dart';

/// Sealed class: state machine authentication.
///
/// Menggunakan `sealed` (Dart 3) supaya compiler bisa
/// exhaustiveness check pada `switch`.
sealed class AuthState {
  const AuthState();
}

/// Sedang bootstrap (baca storage + DB).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Belum ada profil di device → onboarding.
class AuthNeedsOnboarding extends AuthState {
  const AuthNeedsOnboarding();
}

/// Ada profil, tapi PIN belum diverifikasi → unlock.
class AuthNeedsPin extends AuthState {
  final AppProfile profile;
  const AuthNeedsPin(this.profile);
}

/// PIN sudah diverifikasi, tapi belum pilih workspace.
class AuthNeedsWorkspace extends AuthState {
  final AppProfile profile;
  const AuthNeedsWorkspace(this.profile);
}

/// Siap masuk aplikasi utama.
class AuthReady extends AuthState {
  final AppProfile profile;
  final Workspace workspace;
  const AuthReady(this.profile, this.workspace);
}
