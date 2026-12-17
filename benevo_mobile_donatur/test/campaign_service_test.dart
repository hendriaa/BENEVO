import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/campaign_service.dart';

void main() {
  tearDown(() {
    CampaignService.instance.resetClient();
  });

  test('getCategories parses list of categories', () async {
    CampaignService.instance.setClient(
      MockClient((request) async {
        expect(request.url.path, endsWith('/api/categories'));
        return http.Response(
          jsonEncode({
            'data': [
              {
                'category_id': 1,
                'category_name': 'Bencana Alam',
                'description': 'Bantuan bencana',
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final categories = await CampaignService.instance.getCategories();
    expect(categories, hasLength(1));
    expect(categories.first.categoryId, 1);
    expect(categories.first.categoryName, 'Bencana Alam');
  });

  test('getCampaigns passes search and sort query parameters', () async {
    late Uri capturedUri;
    CampaignService.instance.setClient(
      MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'data': [
              {
                'campaign_id': 7,
                'title': 'Bantu Gempa NTT',
                'cover_image_url': null,
                'category_id': 1,
                'penggalang': 'Operator Benevo',
                'target_amount': 100000000,
                'dana_terkumpul': 25000000,
                'persentase': 25,
                'jumlah_donatur': 12,
                'sisa_hari': 10,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final items = await CampaignService.instance.getCampaigns(
      cari: 'gempa',
      urutkan: 'mendesak',
    );
    expect(capturedUri.queryParameters['cari'], 'gempa');
    expect(capturedUri.queryParameters['urutkan'], 'mendesak');
    expect(items, hasLength(1));
    expect(items.first.campaignId, 7);
    expect(items.first.title, 'Bantu Gempa NTT');
  });

  test('getCampaignDetail parses campaign detail payload', () async {
    CampaignService.instance.setClient(
      MockClient((request) async {
        expect(request.url.path, endsWith('/api/campaigns/7'));
        return http.Response(
          jsonEncode({
            'data': {
              'campaign_id': 7,
              'title': 'Bantu Gempa NTT',
              'description': 'Deskripsi lengkap kampanye',
              'cover_image_url': null,
              'status': 'active',
              'category': {'category_id': 1, 'category_name': 'Bencana Alam'},
              'penggalang': 'Operator Benevo',
              'target_amount': 100000000,
              'dana_terkumpul': 25000000,
              'persentase': 25,
              'jumlah_donatur': 12,
              'jumlah_pencairan': 2,
              'start_date': '2026-12-01',
              'end_date': '2026-12-31',
              'sisa_hari': 30,
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final detail = await CampaignService.instance.getCampaignDetail(7);
    expect(detail.campaignId, 7);
    expect(detail.categoryName, 'Bencana Alam');
    expect(detail.jumlahPencairan, 2);
  });
}
