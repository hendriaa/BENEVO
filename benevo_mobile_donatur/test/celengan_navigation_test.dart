import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';
import 'package:benevo_mobile/features/celengan/screens/celengan_benevo_screen.dart';

void main() {
  testWidgets('Tapping Koin Celengan icon or balance on Dashboard navigates to CelenganBenevoScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Koin Celengan badge (Rp + 25.000) is visible on Dashboard
    final coinIcon = find.text('Rp');
    final coinBalance = find.text('25.000');
    expect(coinIcon, findsOneWidget);
    expect(coinBalance, findsOneWidget);

    // Tap the Koin Celengan icon
    await tester.tap(coinIcon);
    await tester.pumpAndSettle();

    // Verify CelenganBenevoScreen is pushed and rendered without errors
    expect(find.byType(CelenganBenevoScreen), findsOneWidget);
    expect(find.text('Celengan Benevo'), findsOneWidget);
    expect(find.text('Saldo Celengan'), findsOneWidget);
    expect(find.text('Riwayat Celengan'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);

    // Verify back arrow pops back to DashboardScreen
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(CelenganBenevoScreen), findsNothing);

    // Tap the balance text on Dashboard again and test "Kembali ke Beranda"
    await tester.tap(coinBalance);
    await tester.pumpAndSettle();
    expect(find.byType(CelenganBenevoScreen), findsOneWidget);

    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(CelenganBenevoScreen), findsNothing);
  });
}
