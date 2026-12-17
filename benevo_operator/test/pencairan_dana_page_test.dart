import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/data/operator_dummy_data.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/pencairan_dana_page.dart';
import 'package:benevo_operator/pages/status_pencairan_dana_page.dart';

void main() {
  testWidgets('PencairanDanaPage submits form to StatusPencairanDanaPage and opens Catatan Pengeluaran', (
    WidgetTester tester,
  ) async {
    final campaign100 = OperatorDummyData.managedCampaigns.firstWhere(
      (item) => item.id == 4,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: PencairanDanaPage(campaign: campaign100),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengajuan Pencairan Dana'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsOneWidget);
    expect(find.text('Rp 30.000.000'), findsOneWidget);
    expect(find.text('Pilih Metode'), findsOneWidget);
    expect(find.text('0/1000'), findsOneWidget);

    // Select Bank BCA (VA)
    await tester.tap(find.byKey(const ValueKey('bank_method_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('BCA (VA)'), findsOneWidget);
    expect(find.text('Mandiri (VA)'), findsOneWidget);
    expect(find.text('BNI (VA)'), findsOneWidget);
    await tester.tap(find.text('BCA (VA)').last);
    await tester.pumpAndSettle();
    expect(find.text('Virtual Account'), findsOneWidget);

    // Fill fields
    await tester.enterText(
      find.byKey(const ValueKey('account_number_field')),
      '3901 2345 6789 0123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('owner_name_field')),
      'Nuraini',
    );
    await tester.enterText(
      find.byKey(const ValueKey('purpose_field')),
      'untuk membeli Semen, Pasir dan Peralatan Berat',
    );
    await tester.enterText(
      find.byKey(const ValueKey('update_news_field')),
      'Dana diajukan untuk pembelian material pengecoran jalan desa.',
    );

    // Attach dummy documents
    final addDocBtn = find.byKey(const ValueKey('add_document_button'));
    await tester.ensureVisible(addDocBtn);
    await tester.tap(addDocBtn);
    await tester.pumpAndSettle();

    expect(find.text('Rincian harga pemesanan barang.pdf'), findsOneWidget);
    expect(find.text('Pengaduk_semen.png'), findsOneWidget);

    // Submit form
    final submitBtn = find.byKey(const ValueKey('submit_pencairan_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.byType(StatusPencairanDanaPage), findsOneWidget);
    expect(find.text('Status Pencairan Dana'), findsOneWidget);
    expect(find.text('Status Pengajuan'), findsOneWidget);
    expect(find.text('menunggu verifikasi'), findsOneWidget);
    expect(find.text('20/11/2026 10:28'), findsOneWidget);
    expect(find.text('Bank - BCA(VA)'), findsOneWidget);
    expect(find.text('3901 2345 6789 0123 - Nuraini'), findsOneWidget);
    expect(
      find.text('untuk membeli Semen, Pasir dan Peralatan Berat'),
      findsOneWidget,
    );

    // Navigate to Catatan Pengeluaran
    final viewExpenseBtn =
        find.byKey(const ValueKey('lihat_catatan_pengeluaran_button'));
    await tester.ensureVisible(viewExpenseBtn);
    await tester.tap(viewExpenseBtn);
    await tester.pumpAndSettle();

    expect(find.byType(CatatanPengeluaranPage), findsOneWidget);
  });
}
