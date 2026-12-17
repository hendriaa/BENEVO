import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/inbox/screens/inbox_screen.dart';
import 'package:benevo_mobile/features/inbox/screens/transaction_success_screen.dart';
import 'package:benevo_mobile/features/inbox/screens/transaction_failed_screen.dart';
import 'package:benevo_mobile/features/refund/screens/refund_detail_screen.dart';
import 'package:benevo_mobile/features/celengan/screens/celengan_benevo_screen.dart';

void main() {
  testWidgets('Notifikasi screen renders 4 tabs and Semua tab items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InboxScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Kabar'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);

    // Verify Semua tab items
    expect(find.text('Darurat Karhutla Kalimantan'), findsOneWidget);
    expect(find.text('Kampanye dihentikan'), findsOneWidget);
    expect(find.text('Bantuan Bencana NTT : Sandang, Pangan, Papan'), findsOneWidget);
    expect(find.text('Rp 50.000'), findsOneWidget);
    expect(find.text('Pencairan Dana'), findsOneWidget);
    expect(find.text('Donasi Berhasil disalurkan!'), findsOneWidget);
  });

  testWidgets('Notifikasi screen can switch between Riwayat, Kabar, and Status tabs', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: InboxScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Riwayat tab
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Refund Donasi'), findsOneWidget);
    expect(find.text('Celengan Siaga Bencana Indonesia'), findsOneWidget);

    // Tap Kabar tab
    await tester.tap(find.text('Kabar'));
    await tester.pumpAndSettle();
    expect(find.text('Pencairan Dana'), findsWidgets);
    expect(find.text('Lihat Selengkapnya'), findsWidgets);

    // Tap Status tab
    await tester.tap(find.text('Status'));
    await tester.pumpAndSettle();
    expect(find.text('Donasi Berhasil disalurkan!'), findsWidgets);
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);
    expect(find.text('Transaksi Donasi Gagal'), findsOneWidget);
    expect(find.text('Refund Donasi Berhasil'), findsOneWidget);
  });

  testWidgets('Semua tab Detail button opens RefundDetailScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InboxScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();

    expect(find.byType(RefundDetailScreen), findsOneWidget);
    expect(find.text('Detail Refund Donasi'), findsOneWidget);
  });

  testWidgets('Inbox Status tab opens RefundDetailScreen and navigates to CelenganBenevoScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: InboxScreen(initialTabIndex: 3),
      ),
    );
    await tester.pumpAndSettle();

    final detailRefundButton = find.widgetWithText(ElevatedButton, 'Detail Refund');
    await tester.ensureVisible(detailRefundButton);
    await tester.pumpAndSettle();
    await tester.tap(detailRefundButton);
    await tester.pumpAndSettle();

    expect(find.byType(RefundDetailScreen), findsOneWidget);
    expect(find.text('Detail Refund Donasi'), findsOneWidget);
    expect(find.text('Refund Donasi anda berhasil!'), findsOneWidget);
    expect(find.text('Darurat Karhutla Kalimantan'), findsWidgets);

    final lihatCelenganButton = find.widgetWithText(ElevatedButton, 'Lihat Celengan');
    await tester.ensureVisible(lihatCelenganButton);
    await tester.pumpAndSettle();
    await tester.tap(lihatCelenganButton);
    await tester.pumpAndSettle();

    expect(find.byType(CelenganBenevoScreen), findsOneWidget);
    expect(find.text('Celengan Benevo'), findsOneWidget);
    expect(find.text('Saldo Celengan'), findsOneWidget);
  });

  testWidgets('TransactionSuccessScreen renders all details properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionSuccessScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transaksi Benevo'), findsOneWidget);
    expect(find.text('Donasi berhasil disalurkan!'), findsOneWidget);
    expect(find.text('KAMPANYE PENERIMA'), findsOneWidget);
    expect(find.text('Rincian Transaksi'), findsOneWidget);
    expect(find.text('Lunas'), findsOneWidget);
    expect(find.text('#BNV-20260921-334456'), findsOneWidget);
    expect(find.text('Unduh E-receipt'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);
  });

  testWidgets('TransactionFailedScreen renders all details properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionFailedScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transaksi Benevo'), findsOneWidget);
    expect(find.text('Pembayaran Belum berhasil'), findsOneWidget);
    expect(find.text('Diagnostik Pembayaran'), findsOneWidget);
    expect(find.text('Auto-Detect'), findsOneWidget);
    expect(find.text('Transaksi Dibatalkan Oleh Sistem Bank'), findsOneWidget);
    expect(find.text('Gagal'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);
  });
}
