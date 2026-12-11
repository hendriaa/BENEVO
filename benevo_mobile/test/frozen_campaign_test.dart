import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_mobile/features/donation/models/campaign_model.dart';
import 'package:benevo_mobile/features/donation/screens/campaign_detail_screen.dart';
import 'package:benevo_mobile/features/donation/widgets/nominal_selection_bottom_sheet.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';

void main() {
  testWidgets(
      'Frozen featured campaign on DashboardScreen disables Berdonasi and shows frozen info',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Bantuan Bencana Gempa NTT: Sandang, Pangan, Papan'),
      findsOneWidget,
    );
    expect(find.text('• Kampanye ini sedang dibekukan'), findsOneWidget);

    final berdonasiFinder = find.widgetWithText(ElevatedButton, 'Berdonasi');
    expect(berdonasiFinder, findsOneWidget);

    final berdonasiBtn = tester.widget<ElevatedButton>(berdonasiFinder);
    expect(berdonasiBtn.onPressed, isNull);

    await tester.ensureVisible(berdonasiFinder);
    await tester.tap(berdonasiFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CampaignDetailScreen), findsNothing);
    expect(find.byType(NominalSelectionBottomSheet), findsNothing);
  });

  testWidgets(
      'Frozen CampaignDetailScreen shows frozen status, dark AppBar, and blocks donation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CampaignDetailScreen(
          campaign: CampaignModel.nttEarthquakeCampaign,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.backgroundColor, const Color(0xFF2B2B2B));

    expect(
      find.text('Dibekukan • Kampanye ini sedang dibekukan'),
      findsOneWidget,
    );

    final donasiBtnFinder =
        find.widgetWithText(ElevatedButton, 'DONASI SEKARANG');
    expect(donasiBtnFinder, findsOneWidget);
    final donasiBtn = tester.widget<ElevatedButton>(donasiBtnFinder);
    expect(donasiBtn.onPressed, isNull);

    await tester.tap(donasiBtnFinder);
    await tester.pumpAndSettle();
    expect(find.byType(NominalSelectionBottomSheet), findsNothing);
  });

  testWidgets(
      'Frozen CampaignDetailScreen blocks openDonationImmediately flow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CampaignDetailScreen(
          campaign: CampaignModel.nttEarthquakeCampaign,
          openDonationImmediately: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NominalSelectionBottomSheet), findsNothing);
    expect(
      find.text(
        'Kampanye ini sedang dibekukan dan tidak dapat menerima donasi.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Normal campaign still allows opening donation bottom sheet',
      (WidgetTester tester) async {
    const normalCampaign = CampaignModel(
      id: 'campaign_normal',
      title: 'Kampanye Normal Aktif',
      category: 'PENDIDIKAN',
      imageUrl: 'assets/images/campaigns/s5_pendidikan.png',
      currentAmount: 10000000,
      targetAmount: 50000000,
      donorsCount: 100,
      updatesCount: 2,
      disbursementsCount: 1,
      organizerName: 'Benevo',
      organizerAvatarUrl: 'assets/images/aktivis_avatar.png',
      storyDate: '20 Agustus 2026',
      storyContent: 'Konten kampanye normal.',
      urgentNeeds: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(campaign: normalCampaign),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tersedia'), findsOneWidget);
    final donasiBtnFinder =
        find.widgetWithText(ElevatedButton, 'DONASI SEKARANG');
    final donasiBtn = tester.widget<ElevatedButton>(donasiBtnFinder);
    expect(donasiBtn.onPressed, isNotNull);

    await tester.tap(donasiBtnFinder);
    await tester.pumpAndSettle();
    expect(find.byType(NominalSelectionBottomSheet), findsOneWidget);
  });
}
