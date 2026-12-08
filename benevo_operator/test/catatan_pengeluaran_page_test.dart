import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pemasukan_dana_page.dart';
import 'package:benevo_operator/widgets/operator_bottom_nav_bar.dart';

void main() {
  testWidgets('CatatanPengeluaranPage renders table matching screenshot and navigates via navbar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CatatanPengeluaranPage(operatorName: 'Operator Benevo'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catatan Pengeluaran'), findsOneWidget);
    expect(find.text('Tanggal\n& Waktu'), findsOneWidget);
    expect(find.text('Metode\nPencairan'), findsOneWidget);
    expect(find.text('Kampanye'), findsOneWidget);
    expect(find.text('Keterangan'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);

    expect(find.text('12 Sep 2026'), findsOneWidget);
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('21 Sep 2026'), findsOneWidget);
    expect(find.text('01 Okt 2026'), findsOneWidget);
    expect(find.text('11 Okt 2026'), findsOneWidget);
    expect(find.text('18 Okt 2026'), findsOneWidget);

    expect(find.text('BCA (VA)'), findsNWidgets(2));
    expect(find.text('BNI (VA)'), findsOneWidget);
    expect(find.text('Mandiri'), findsNWidgets(2));

    expect(find.text('Bantu Korban Banjir Bandang Fontaine'), findsOneWidget);
    expect(find.text('Sumbangan Berkah Panti Asuhan Fathul'), findsOneWidget);
    expect(find.text('Penanaman 250.000 pohon di sumatra'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsOneWidget);
    expect(find.text('Beasiswa untuk anak-anak pelosok'), findsOneWidget);

    expect(find.text('Sembako, Air Bersih, Peralatan Masak'), findsOneWidget);
    expect(find.text('Sembako dan Pakaian Layak'), findsOneWidget);
    expect(find.text('Alat berkebun dan Bibit Pohon'), findsOneWidget);
    expect(find.text('Semen, Pasir dan Peralatan Berat'), findsOneWidget);
    expect(find.text('Uang Tunai, Fasilitas Sekolah dan Alat Tulis'), findsOneWidget);

    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Disetujui'), findsNWidgets(3));
    expect(find.text('Ditolak'), findsOneWidget);

    expect(find.byType(OperatorBottomNavBar), findsOneWidget);

    // Navigate to Pemasukan Dana, Manajemen Kampanye, and Dashboard
    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_2')));
    await tester.pumpAndSettle();
    expect(find.byType(PemasukanDanaPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_1')));
    await tester.pumpAndSettle();
    expect(find.byType(ManajemenKampanyePage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_nav_tab_0')));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });
}
