import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/donation/screens/campaign_detail_screen.dart';
import 'package:benevo_mobile/features/donation/widgets/report_campaign_bottom_sheet.dart';
import 'package:benevo_mobile/features/donation/widgets/report_success_dialog.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';

void main() {
  testWidgets('Report Campaign: Batal closes bottom sheet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final reportButton = find.byIcon(Icons.outlined_flag_rounded);
    expect(reportButton, findsOneWidget);
    await tester.tap(reportButton);
    await tester.pumpAndSettle();

    expect(find.byType(ReportCampaignBottomSheet), findsOneWidget);
    expect(find.text('Laporkan Kampanye'), findsOneWidget);
    expect(find.text('Dugaan penyalahgunaan Dana'), findsOneWidget);
    expect(find.text('Foto atau Konten menyesatkan'), findsOneWidget);
    expect(find.text('Informasi kampanye tidak jelas'), findsOneWidget);
    expect(find.text('Indikasi Kampanye Palsu'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
    expect(find.text('0/100'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Batal'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportCampaignBottomSheet), findsNothing);
    expect(find.byType(CampaignDetailScreen), findsOneWidget);
  });

  testWidgets('Report Campaign: validation, submit, and Kembali ke Kampanye', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.outlined_flag_rounded));
    await tester.pumpAndSettle();

    // Tap submit before filling required fields
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim Laporan'));
    await tester.pump();
    expect(
      find.text('Pilih jenis laporan dan isi keterangan alasan terlebih dahulu.'),
      findsOneWidget,
    );

    // Select report type and enter reason
    await tester.tap(find.text('Dugaan penyalahgunaan Dana'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Dana tidak jelas');
    await tester.pump();
    expect(find.text('16/100'), findsOneWidget);

    // Submit report
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim Laporan'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportCampaignBottomSheet), findsNothing);
    expect(find.byType(ReportSuccessDialog), findsOneWidget);
    expect(find.text('Laporan Terkirim'), findsOneWidget);
    expect(find.text('Kampanye'), findsOneWidget);
    expect(find.text('Jenis laporan'), findsOneWidget);
    expect(find.text('Dugaan penyalahgunaan Dana'), findsOneWidget);

    // Tap Kembali ke Kampanye
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Kembali ke Kampanye'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ReportSuccessDialog), findsNothing);
    expect(find.byType(CampaignDetailScreen), findsOneWidget);
  });

  testWidgets('Report Campaign: Beranda button navigates to DashboardScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.outlined_flag_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Indikasi Kampanye Palsu'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Terindikasi palsu');
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim Laporan'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportSuccessDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Beranda'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('Report widgets fit cleanly on 375x812 mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                final result = await ReportCampaignBottomSheet.show(
                  context,
                  campaignTitle:
                      'Bantuan Bencana Gempa NTT: Sandang, Pangan, Papan',
                );
                if (result != null && context.mounted) {
                  await ReportSuccessDialog.show(
                    context,
                    campaignTitle:
                        'Bantuan Bencana Gempa NTT: Sandang, Pangan, Papan',
                    reportType: result.reportType,
                  );
                }
              },
              child: const Text('Laporkan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Laporkan'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportCampaignBottomSheet), findsOneWidget);

    await tester.tap(find.text('Lainnya'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Alasan uji coba');
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirim Laporan'));
    await tester.pumpAndSettle();

    expect(find.byType(ReportSuccessDialog), findsOneWidget);
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Kembali ke Kampanye'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReportSuccessDialog), findsNothing);
  });

  testWidgets('Dashboard flag button opens CampaignDetailScreen and report sheet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final dashboardFlagButton = find.byIcon(Icons.outlined_flag_rounded);
    expect(dashboardFlagButton, findsOneWidget);
    await tester.ensureVisible(dashboardFlagButton);
    await tester.tap(dashboardFlagButton);
    await tester.pumpAndSettle();

    expect(find.byType(CampaignDetailScreen), findsOneWidget);
    expect(find.byType(ReportCampaignBottomSheet), findsOneWidget);
    expect(find.text('Laporkan Kampanye'), findsOneWidget);
  });
}
