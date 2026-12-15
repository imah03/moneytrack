import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/placeholder_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/create_profile_screen.dart';
import '../../features/onboarding/presentation/pin_setup_screen.dart';
import '../../features/onboarding/presentation/pin_unlock_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/auth_provider.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/auth_state.dart';
import '../../features/workspace/presentation/create_workspace_screen.dart';

class Routes {
  Routes._();
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String createProfile = '/profile/create';
  static const String pinSetup = '/pin-setup';
  static const String pinUnlock = '/pin-unlock';
  static const String createWorkspace = '/workspace/create';
  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';
}

/// Router yang reaktif terhadap perubahan auth state.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final location = state.matchedLocation;

      // Sedang loading bootstrap → biarkan di splash
      // (isLoading && !hasValue) = bootstrap pertama. Saat reload karena session
      // berubah, nilai lama dipakai dulu agar tidak berkedip ke splash.
      if (authAsync.isLoading && !authAsync.hasValue) {
        return location == Routes.splash ? null : Routes.splash;
      }

      // Error → tampilkan splash dengan error (atau halaman error nanti)
      if (authAsync.hasError && !authAsync.hasValue) {
        return location == Routes.splash ? null : Routes.splash;
      }

      final auth = authAsync.requireValue;

      return switch (auth) {
        AuthLoading() => Routes.splash,
        AuthNeedsOnboarding() =>
          _allowed(location, const [
            Routes.welcome,
            Routes.createProfile,
            Routes.pinSetup,
          ])
              ? null
              : Routes.welcome,
        AuthNeedsPin() =>
          _allowed(location, const [Routes.pinUnlock])
              ? null
              : Routes.pinUnlock,
        AuthNeedsWorkspace() =>
          _allowed(location, const [Routes.createWorkspace])
              ? null
              : Routes.createWorkspace,
        AuthReady() =>
          _allowed(location, _mainAppRoutes) ? null : Routes.home,
      };
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.createProfile,
        builder: (_, __) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: Routes.pinSetup,
        builder: (_, state) => PinSetupScreen(
          displayName: state.uri.queryParameters['name'] ?? '',
          pin: state.uri.queryParameters['pin'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.pinUnlock,
        builder: (_, __) => const PinUnlockScreen(),
      ),
      GoRoute(
        path: Routes.createWorkspace,
        builder: (_, __) => const CreateWorkspaceScreen(),
      ),
      // Main app — 5 tab
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, __) =>
                  const PlaceholderScreen(title: 'Home', icon: Icons.home),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.transactions,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Transaksi', icon: Icons.receipt_long),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.budget,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Anggaran', icon: Icons.pie_chart),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.reports,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Laporan', icon: Icons.bar_chart),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});

const _mainAppRoutes = <String>[
  Routes.home,
  Routes.transactions,
  Routes.budget,
  Routes.reports,
  Routes.profile,
];

bool _allowed(String location, List<String> allowed) =>
    allowed.contains(location);

/// Bridge Riverpod → GoRouter refreshListenable.
///
/// Setiap kali authStateProvider berubah (login, logout, dsb),
/// router akan re-run `redirect`.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
