import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/campaign_service.dart';
import 'package:benevo_mobile/features/home/screens/category_campaigns_screen.dart';

void main() {
  tearDown(() {
    CampaignService.instance.resetClient();
  });

  testWidgets('CategoryCampaignsScreen shows only campaigns matching selected category', (
    WidgetTester tester,
  ) async {
    CampaignService.instance.setClient(
      MockClient((request) async {
        if (request.url.path == '/api/categories') {
          return http.Response(
            jsonEncode({
              'data': [
                {'category_id': 4, 'category_name': 'Bencana Alam'},
                {'category_id': 5, 'category_name': 'Medis & Kesehatan'},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/campaigns' &&
            request.url.queryParameters['kategori'] == '5') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'campaign_id': 3,
                  'title': 'Genggaman Tangan, untuk Operasi Pejuang Kanker',
                  'status': 'active',
                  'cover_image_url': null,
                  'category_id': 5,
                  'category_name': 'Medis & Kesehatan',
                  'penggalang': 'Operator Benevo',
                  'operator_role': 'admin',
                  'target_amount': 100000000,
                  'dana_terkumpul': 5000000,
                  'persentase': 5,
                  'jumlah_donatur': 10,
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
        home: CategoryCampaignsScreen(categoryTitle: 'Bantuan & Medis'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Genggaman Tangan, untuk Operasi Pejuang Kanker'),
      findsOneWidget,
    );
  });

  testWidgets('CategoryCampaignsScreen shows empty state when category has no campaigns', (
    WidgetTester tester,
  ) async {
    String? requestedKategori;
    CampaignService.instance.setClient(
      MockClient((request) async {
        if (request.url.path == '/api/categories') {
          return http.Response(
            jsonEncode({
              'data': [
                {'category_id': 4, 'category_name': 'Bencana Alam'},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/campaigns') {
          requestedKategori = request.url.queryParameters['kategori'];
          if (requestedKategori == 'Panti Asuhan') {
            return http.Response(jsonEncode({'data': []}), 200);
          }
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'campaign_id': 2,
                  'title': 'Bantuan Bencana NTT',
                  'status': 'active',
                  'category_id': 4,
                  'category_name': 'Bencana Alam',
                  'target_amount': 1000000,
                  'dana_terkumpul': 0,
                  'persentase': 0,
                  'jumlah_donatur': 0,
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
        home: CategoryCampaignsScreen(categoryTitle: 'Panti Asuhan'),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestedKategori, 'Panti Asuhan');
    expect(find.text('Bantuan Bencana NTT'), findsNothing);
    expect(
      find.text('Belum ada kampanye untuk kategori "Panti Asuhan".'),
      findsOneWidget,
    );
  });
}
