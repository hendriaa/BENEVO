import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:benevo_operator/data/operator_dummy_data.dart';
import 'package:benevo_operator/pages/detail_kampanye_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pencairan_dana_page.dart';

void main() {
  testWidgets('DetailKampanyePage disables Pencairan Dana button when campaign is below 100%', (
    WidgetTester tester,
  ) async {
    final campaign60 = OperatorDummyData.managedCampaigns.firstWhere(
      (item) => item.id == 2,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DetailKampanyePage(campaign: campaign60),
      ),
    );
    await tester.pumpAndSettle();

    final buttonFinder = find.byKey(const ValueKey('ajukan_pencairan_button'));
    await tester.ensureVisible(buttonFinder);

    final button = tester.widget<ElevatedButton>(buttonFinder);
    expect(button.onPressed, isNull);

    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(find.byType(PencairanDanaPage), findsNothing);
    expect(find.byType(DetailKampanyePage), findsOneWidget);
  });

  testWidgets('DetailKampanyePage enables Pencairan Dana at 100% and navigates to PencairanDanaPage', (
    WidgetTester tester,
  ) async {
    final campaign100 = OperatorDummyData.managedCampaigns.firstWhere(
      (item) => item.id == 4,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DetailKampanyePage(campaign: campaign100),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detail Kampanye'), findsOneWidget);
    expect(find.text('Pengecoran Jalan Desa Purukan'), findsOneWidget);
    expect(find.text('Piayu, Kepulauan Riau'), findsOneWidget);
    expect(find.text('234/1000'), findsOneWidget);
    expect(find.text('Rp 30.000.000'), findsOneWidget);

    final buttonFinder = find.byKey(const ValueKey('ajukan_pencairan_button'));
    await tester.ensureVisible(buttonFinder);

    final button = tester.widget<ElevatedButton>(buttonFinder);
    expect(button.onPressed, isNotNull);

    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    expect(find.byType(PencairanDanaPage), findsOneWidget);
    expect(find.text('Pengajuan Pencairan Dana'), findsOneWidget);
  });

  testWidgets('Tapping campaign card in ManajemenKampanyePage opens DetailKampanyePage and Tutup returns', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ManajemenKampanyePage(operatorName: 'Operator Benevo'),
      ),
    );
    await tester.pumpAndSettle();

    final campaignCard = find.text('Pengecoran Jalan Desa Purukan');
    await tester.ensureVisible(campaignCard);
    await tester.tap(campaignCard);
    await tester.pumpAndSettle();

    expect(find.byType(DetailKampanyePage), findsOneWidget);

    final tutupBtn = find.byKey(const ValueKey('tutup_detail_button'));
    await tester.ensureVisible(tutupBtn);
    await tester.tap(tutupBtn);
    await tester.pumpAndSettle();

    expect(find.byType(DetailKampanyePage), findsNothing);
    expect(find.byType(ManajemenKampanyePage), findsOneWidget);
  });
}
