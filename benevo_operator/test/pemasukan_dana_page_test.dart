import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pemasukan_dana_page.dart';
import 'package:benevo_operator/widgets/operator_bottom_nav_bar.dart';

void main() {
  testWidgets('PemasukanDanaPage renders summary cards, table rows, filters, and nav', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PemasukanDanaPage(operatorName: 'Operator Benevo'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pemasukan Dana'), findsOneWidget);
    expect(find.text('Berhasil'), findsNWidgets(8));
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Gagal'), findsNWidgets(4));
    expect(find.text('3'), findsOneWidget);

    expect(find.text('Kampanye'), findsNWidgets(2));
    expect(find.text('Metode Pembayaran'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    expect(find.text('Nominal'), findsOneWidget);
    expect(find.text('Donatur'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);

    expect(find.text('Hasiani'), findsOneWidget);
    expect(find.text('Rp100.000'), findsOneWidget);
    expect(find.text('Anggun'), findsOneWidget);
    expect(find.text('dewardi'), findsOneWidget);
    expect(find.text('agatha'), findsOneWidget);
    expect(find.text('Putri'), findsOneWidget);
    expect(find.text('Defiya'), findsOneWidget);
    expect(find.text('Fhara'), findsOneWidget);
    expect(find.text('Rasya'), findsOneWidget);
    expect(find.text('Headina'), findsOneWidget);
    expect(find.text('Khayra'), findsOneWidget);

    // Filter by Metode Pembayaran: QRIS
    await tester.tap(find.byKey(const ValueKey('income_method_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('BCA (VA)'), findsOneWidget);
    expect(find.text('Mandiri (VA)'), findsOneWidget);
    expect(find.text('BNI (VA)'), findsOneWidget);
    await tester.tap(find.text('QRIS').last);
    await tester.pumpAndSettle();

    expect(find.text('Hasiani'), findsOneWidget);
    expect(find.text('Putri'), findsOneWidget);
    expect(find.text('Anggun'), findsNothing);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    // Unified bottom navbar navigation
    expect(find.byType(OperatorBottomNavBar), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_3')));
    await tester.pumpAndSettle();
    expect(find.byType(CatatanPengeluaranPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_1')));
    await tester.pumpAndSettle();
    expect(find.byType(ManajemenKampanyePage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_0')));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });
}
