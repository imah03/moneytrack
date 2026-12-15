import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';

void main() {
  testWidgets('App shell menampilkan 5 tab bottom navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MoneyTrackApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    // Pindah ke tab Transaksi
    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon di pertemuan berikutnya'), findsOneWidget);
  });
}
