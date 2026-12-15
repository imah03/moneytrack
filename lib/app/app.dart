import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget aplikasi MoneyTrack.
///
/// ConsumerWidget karena root bisa reaktif terhadap provider
/// (misal: tema gelap nanti).
class MoneyTrackApp extends ConsumerWidget {
  const MoneyTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'MoneyTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
