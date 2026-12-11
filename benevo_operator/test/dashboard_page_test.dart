import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pemasukan_dana_page.dart';
import 'package:benevo_operator/widgets/operator_bottom_nav_bar.dart';

void main() {
  testWidgets('DashboardPage renders dummy data and navigates across all 4 Operator pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(operatorName: 'Operator Benevo'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Kampanye Aktif'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Dana Terkumpul'), findsOneWidget);
    expect(find.text('12.000.000'), findsOneWidget);

    expect(find.text('Aktivitas Seluruh Kampanye'), findsOneWidget);
    expect(find.text('Terkumpul'), findsOneWidget);
    expect(find.text('Tersalurkan'), findsOneWidget);
    expect(find.text('Senin'), findsOneWidget);
    expect(find.text('Minggu'), findsOneWidget);

    expect(find.text('Kampanye Saya'), findsOneWidget);
    expect(find.text('Bantu Korban Banjir Bandang Fontaine'), findsOneWidget);
    expect(find.text('Sumbangan Berkah Panti Asuhan Fathul'), findsOneWidget);
    expect(find.text('Pengecoran jalan desa purukan'), findsOneWidget);

    expect(find.byType(OperatorBottomNavBar), findsOneWidget);

    // Navigate to Manajemen Kampanye via tab 1
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_1')));
    await tester.pumpAndSettle();
    expect(find.byType(ManajemenKampanyePage), findsOneWidget);

    // Navigate to Pemasukan Dana via tab 2
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_2')));
    await tester.pumpAndSettle();
    expect(find.byType(PemasukanDanaPage), findsOneWidget);

    // Navigate to Catatan Pengeluaran via tab 3
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_3')));
    await tester.pumpAndSettle();
    expect(find.byType(CatatanPengeluaranPage), findsOneWidget);

    // Return to Dashboard via tab 0
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_0')));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);

    // Open profile sheet and logout back to LoginPage
    await tester.tap(find.byKey(const ValueKey('operator_profile_button')));
    await tester.pumpAndSettle();
    expect(find.text('Operator Benevo'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_logout_button')));
    await tester.pumpAndSettle();
    expect(find.text('Yakin Anda mau Keluar dari\nAplikasi?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_logout_confirm_button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
