import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  // Wajib dipanggil sebelum akses plugin (path_provider, sqlite, dsb.)
  WidgetsFlutterBinding.ensureInitialized();

  // ProviderScope = root container Riverpod. Semua provider hidup di dalamnya.
  runApp(const ProviderScope(child: MoneyTrackApp()));
}
