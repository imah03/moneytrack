import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/features/onboarding/presentation/welcome_screen.dart';

void main() {
  // Sejak Pertemuan 2, app dijaga auth gate (butuh DB + secure storage),
  // jadi widget test hanya memeriksa layar Welcome secara terpisah.
  testWidgets('Welcome screen menampilkan tombol Mulai', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: WelcomeScreen()),
      ),
    );

    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Tentang aplikasi'), findsOneWidget);
  });
}
