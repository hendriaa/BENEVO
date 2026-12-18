import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/campaign_service.dart';
import 'package:benevo_mobile/features/donation/screens/campaign_detail_screen.dart';
import 'package:benevo_mobile/features/donation/widgets/share_campaign_bottom_sheet.dart';

void main() {
  tearDown(() {
    CampaignService.instance.resetClient();
  });

  testWidgets('CampaignDetailScreen hides favorite and three-dots buttons, shows share sheet and copies link', (
    WidgetTester tester,
  ) async {
    String? copiedClipboardText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedClipboardText = args['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    CampaignService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/share') && request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'message': 'Link berbagi kampanye siap digunakan.',
              'data': {
                'id': 1,
                'campaign_id': 2,
                'share_code': 'abc123xyz0',
                'share_url': 'http://127.0.0.1:8000/s/abc123xyz0',
                'app_link': 'benevo://campaign/abc123xyz0',
                'click_count': 0,
              },
            }),
            201,
          );
        }
        return http.Response('{"message": "Not found"}', 404);
      }),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Favorite button & 3-dots menu must NOT exist
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);

    // 2. Share button exists and opens ShareCampaignBottomSheet
    final shareButton = find.byIcon(Icons.share_outlined);
    expect(shareButton, findsOneWidget);
    await tester.tap(shareButton);
    await tester.pumpAndSettle();

    expect(find.byType(ShareCampaignBottomSheet), findsOneWidget);
    expect(find.text('Bagikan Kampanye'), findsOneWidget);
    expect(find.text('http://127.0.0.1:8000/s/abc123xyz0'), findsOneWidget);

    // 3. Copy link button copies to clipboard
    await tester.tap(find.text('Salin Link'));
    await tester.pump();

    expect(copiedClipboardText, 'http://127.0.0.1:8000/s/abc123xyz0');
    expect(find.text('Link Disalin'), findsOneWidget);
  });

  testWidgets('CampaignDetailScreen can load campaign by shareCode', (
    WidgetTester tester,
  ) async {
    CampaignService.instance.setClient(
      MockClient((request) async {
        if (request.url.path == '/api/share/kodeunik99' &&
            request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': {
                'campaign_id': 5,
                'title': 'Patungan Untuk Hutan',
                'description': 'Mari selamatkan hutan bersama.',
                'cover_image_url': null,
                'status': 'active',
                'category': {'category_id': 5, 'category_name': 'Lingkungan'},
                'penggalang': 'Operator Benevo',
                'target_amount': 10000000,
                'dana_terkumpul': 2500000,
                'persentase': 25,
                'jumlah_donatur': 12,
                'jumlah_pencairan': 0,
                'start_date': '2026-09-01',
                'end_date': '2026-12-31',
                'sisa_hari': 13,
              },
            }),
            200,
          );
        }
        return http.Response('{"message": "Not found"}', 404);
      }),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: CampaignDetailScreen(shareCode: 'kodeunik99'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Patungan Untuk Hutan'), findsOneWidget);
    expect(find.text('Mari selamatkan hutan bersama.'), findsOneWidget);
  });
}
