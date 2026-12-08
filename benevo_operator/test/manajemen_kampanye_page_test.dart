import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pemasukan_dana_page.dart';
import 'package:benevo_operator/widgets/operator_bottom_nav_bar.dart';

void main() {
  testWidgets('ManajemenKampanyePage renders all cards, dropdown filters, and nav', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ManajemenKampanyePage(operatorName: 'Operator Benevo'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Manajemen Kampanye'), findsOneWidget);
    expect(find.text('+ Buat Kampanye'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('5 Kampanye'), findsOneWidget);

    expect(find.text('Beasiswa untuk anak-anak desa pelosok'), findsOneWidget);
    expect(find.text('Bantu Korban Banjir Bandang Fontaine'), findsOneWidget);
    expect(find.text('Sumbangan Berkah Panti Asuhan Fathul'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsOneWidget);
    expect(find.text('Penanaman 250.000 pohon di Sumatra'), findsOneWidget);

    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Aktif'), findsNWidgets(2));
    expect(find.text('cairkan dana'), findsOneWidget);
    expect(find.text('selesai'), findsOneWidget);
    expect(find.text('dibekukan'), findsOneWidget);

    // Open Kategori dropdown and filter by Bencana Alam
    await tester.tap(find.byKey(const ValueKey('kategori_filter_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Balita dan Anak Sakit'), findsOneWidget);
    expect(find.text('Karya Kreatif dan modal usaha'), findsOneWidget);
    await tester.tap(find.text('Bencana Alam').last);
    await tester.pumpAndSettle();

    expect(find.text('1 Kampanye'), findsOneWidget);
    expect(find.text('Bantu Korban Banjir Bandang Fontaine'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsNothing);

    // Reset Kategori filter back to all
    await tester.tap(find.byKey(const ValueKey('kategori_filter_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bencana Alam').last);
    await tester.pumpAndSettle();
    expect(find.text('5 Kampanye'), findsOneWidget);

    // Open Status dropdown and verify 4 options
    await tester.tap(find.byKey(const ValueKey('status_filter_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Dibekukan'), findsOneWidget);
    await tester.tap(find.text('Selesai').last);
    await tester.pumpAndSettle();
    expect(find.text('1 Kampanye'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsOneWidget);

    // Unified bottom navbar navigation
    expect(find.byType(OperatorBottomNavBar), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_2')));
    await tester.pumpAndSettle();
    expect(find.byType(PemasukanDanaPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_3')));
    await tester.pumpAndSettle();
    expect(find.byType(CatatanPengeluaranPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_0')));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });
}
