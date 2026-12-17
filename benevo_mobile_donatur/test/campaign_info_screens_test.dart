import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/donation/screens/campaign_detail_screen.dart';
import 'package:benevo_mobile/features/donation/screens/kabar_terbaru_screen.dart';
import 'package:benevo_mobile/features/donation/screens/penggunaan_dana_screen.dart';

void main() {
  testWidgets(
      'Rincian Penggunaan Dana opens PenggunaanDanaScreen and Tutup pops back',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.text('Rincian Penggunaan Dana');
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.byType(PenggunaanDanaScreen), findsOneWidget);
    expect(find.text('Penggunaan Dana'), findsOneWidget);
    expect(
      find.text('Penyerahan 2000 kotak dus sembako ke pengungsian NTT'),
      findsOneWidget,
    );
    expect(find.text('26 Agustus 2026'), findsOneWidget);
    expect(
      find.text('Pencairan Dana sebesar Rp387.000.000'),
      findsOneWidget,
    );
    expect(
      find.text('Ke rekening BCA *** **** **** ***** 3467 a/n Bagas Nugroho'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Tutup'));
    await tester.pumpAndSettle();

    expect(find.byType(PenggunaanDanaScreen), findsNothing);
    expect(find.byType(CampaignDetailScreen), findsOneWidget);
  });

  testWidgets('Kabar Terbaru opens KabarTerbaruScreen and Tutup pops back',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.text('Kabar Terbaru').last;
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.byType(KabarTerbaruScreen), findsOneWidget);
    expect(find.text('Kabar Terbaru'), findsOneWidget);
    expect(
      find.text('Penyerahan 2000 kotak dus sembako ke pengungsian NTT'),
      findsOneWidget,
    );
    expect(find.text('26 Agustus 2026'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Tutup'));
    await tester.pumpAndSettle();

    expect(find.byType(KabarTerbaruScreen), findsNothing);
    expect(find.byType(CampaignDetailScreen), findsOneWidget);
  });
}
