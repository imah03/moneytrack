import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Semua definisi route aplikasi.
///
/// Blueprint §6: 5 tab utama → Home, Transactions, Budget, Reports, Profile.
/// Menggunakan StatefulShellRoute supaya tiap tab punya
/// navigation stack sendiri (misal: buka detail transaksi, pindah tab,
/// balik lagi → tetap di detail transaksi).
///
/// Catatan smoke test (Langkah 6.3): untuk mencoba DbSmokeTestScreen,
/// tambahkan
///   import '../../features/dashboard/presentation/db_smoke_test_screen.dart';
/// lalu ganti builder route Home menjadi `const DbSmokeTestScreen()`.
/// Setelah selesai, kembalikan ke PlaceholderScreen seperti di bawah.
final appRouter = GoRouter(
  initialLocation: Routes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, __) =>
                  const PlaceholderScreen(title: 'Home', icon: Icons.home),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.transactions,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Transaksi', icon: Icons.receipt_long),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.budget,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Anggaran', icon: Icons.pie_chart),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.reports,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Laporan', icon: Icons.bar_chart),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Profil', icon: Icons.person),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Konstanta path route — hindari hardcode string di banyak tempat.
class Routes {
  Routes._();

  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String budget = '/budget';
  static const String reports = '/reports';
  static const String profile = '/profile';
}

/// App shell dengan bottom navigation.
///
/// StatefulShellRoute.indexedStack memberi kita `StatefulNavigationShell`
/// yang bisa `.goBranch(index)` — inilah yang menghubungkan BottomNav
/// ke navigasi nested.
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
          // initialLocation=true jika user menekan tab yang sedang aktif
          // → reset ke root branch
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

/// Placeholder sementara — akan diganti per fitur di pertemuan berikutnya.
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Coming soon di pertemuan berikutnya',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
