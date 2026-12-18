import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/campaign_service.dart';
import 'package:benevo_mobile/features/home/screens/search_screen.dart';

void main() {
  tearDown(() {
    CampaignService.instance.resetClient();
  });

  test('CampaignService.getCampaigns sends category, keyword, sort, status, condition, and organizer params', () async {
    Uri? capturedUri;
    CampaignService.instance.setClient(
      MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'data': [
              {
                'campaign_id': 2,
                'title': 'Bantuan Bencana NTT',
                'status': 'active',
                'cover_image_url': null,
                'category_id': 4,
                'category_name': 'Bencana Alam',
                'penggalang': 'Operator Benevo',
                'operator_role': 'admin',
                'target_amount': 500000000,
                'dana_terkumpul': 125000,
                'persentase': 0,
                'jumlah_donatur': 2,
                'sisa_hari': 13,
              },
            ],
          }),
          200,
        );
      }),
    );

    final items = await CampaignService.instance.getCampaigns(
      kategori: 4,
      cari: 'NTT',
      urutkan: 'jumlah_donasi',
      status: 'active',
      kondisi: 'berjalan',
      penggalang: 'benevo',
    );

    expect(items.length, 1);
    expect(items.first.title, 'Bantuan Bencana NTT');
    expect(capturedUri?.queryParameters['kategori'], '4');
    expect(capturedUri?.queryParameters['cari'], 'NTT');
    expect(capturedUri?.queryParameters['urutkan'], 'jumlah_donasi');
    expect(capturedUri?.queryParameters['status'], 'active');
    expect(capturedUri?.queryParameters['kondisi'], 'berjalan');
    expect(capturedUri?.queryParameters['penggalang'], 'benevo');
  });

  testWidgets('SearchScreen displays real API search results when typing keyword', (
    WidgetTester tester,
  ) async {
    CampaignService.instance.setClient(
      MockClient((request) async {
        final cari = request.url.queryParameters['cari'];
        if (cari == 'NTT') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'campaign_id': 2,
                  'title': 'Bantuan Bencana NTT : Sandang, Pangan, Papan',
                  'status': 'active',
                  'cover_image_url': null,
                  'category_id': 4,
                  'category_name': 'Bencana Alam',
                  'penggalang': 'Operator Benevo',
                  'operator_role': 'admin',
                  'target_amount': 500000000,
                  'dana_terkumpul': 125000,
                  'persentase': 0,
                  'jumlah_donatur': 2,
                  'sisa_hari': 13,
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'data': []}), 200);
      }),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SearchScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'NTT');
    await tester.pumpAndSettle();

    expect(find.text('Hasil Pencarian "NTT"'), findsOneWidget);
    expect(
      find.text('Bantuan Bencana NTT : Sandang, Pangan, Papan'),
      findsOneWidget,
    );
  });
}
