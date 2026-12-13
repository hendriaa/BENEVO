import 'dart:convert';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/core/services/authenticated_http_client.dart';
import 'package:benevo_mobile/core/services/token_storage.dart';
import 'package:benevo_operator/pages/catatan_pengeluaran_page.dart';
import 'package:benevo_operator/pages/dashboard_page.dart';
import 'package:benevo_operator/pages/manajemen_kampanye_page.dart';
import 'package:benevo_operator/pages/pemasukan_dana_page.dart';
import 'package:benevo_operator/services/operator_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late InMemoryTokenStorage storage;
  late OperatorApiService fakeApi;

  setUp(() async {
    storage = InMemoryTokenStorage();
    AuthSession.instance.configureForTesting(storage: storage);
    await AuthSession.instance.clear();
    AuthSession.instance.setSession(
      token: 'test-op-token',
      userId: 4,
      userName: 'Operator Live',
      userEmail: 'operator@benevo.org',
      userPhone: '081234567890',
      userRole: 'operator',
    );

    final httpClient = AuthenticatedHttpClient(
      clientFactory: () => MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/operator/dashboard')) {
          return http.Response(
            jsonEncode({
              'data': {
                'operator': {
                  'user_id': 4,
                  'name': 'Operator Live',
                  'email': 'operator@benevo.org',
                  'phone': '081234567890',
                  'role': 'operator',
                },
                'active_campaigns_count': 2,
                'total_collected_amount': 7500000,
                'unread_notifications_count': 1,
                'weekly_activity': [
                  {'day': 'Senin', 'terkumpul': 2500000, 'tersalurkan': 0},
                  {'day': 'Selasa', 'terkumpul': 5000000, 'tersalurkan': 1000000},
                ],
                'my_campaigns': [
                  {
                    'campaign_id': 10,
                    'title': 'Kampanye Nyata API',
                    'status_label': 'Aktif',
                    'target_amount': 10000000,
                    'collected_amount': 7500000,
                    'progress_percent': 75,
                    'remaining_days': 8,
                  },
                ],
              },
            }),
            200,
          );
        }

        if (path.endsWith('/operator/campaigns')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'campaign_id': 10,
                  'category_id': 1,
                  'category_name': 'Bencana Alam',
                  'title': 'Kampanye Nyata API',
                  'description': 'Deskripsi dari API',
                  'status': 'active',
                  'status_key': 'aktif',
                  'status_label': 'Aktif',
                  'target_amount': 10000000,
                  'collected_amount': 7500000,
                  'available_balance': 7500000,
                  'progress_percent': 75,
                  'remaining_days': 8,
                  'can_disburse': false,
                  'cover_image_url': 'assets/images/campaigns/s2_banjir.png',
                  'start_date': '01/12/2026',
                  'end_date': '20/12/2026',
                  'location': 'Bandung',
                },
              ],
            }),
            200,
          );
        }

        if (path.endsWith('/categories')) {
          return http.Response(
            jsonEncode({
              'data': [
                {'category_id': 1, 'category_name': 'Bencana Alam'},
              ],
            }),
            200,
          );
        }

        if (path.endsWith('/operator/incomes')) {
          return http.Response(
            jsonEncode({
              'summary': {'success_count': 1, 'failed_count': 0},
              'filters': {
                'campaigns': [
                  {'campaign_id': 10, 'title': 'Kampanye Nyata API'},
                ],
                'payment_methods': ['QRIS'],
              },
              'data': [
                {
                  'donation_id': 99,
                  'nominal': 250000,
                  'donor_name': 'Hamba Allah',
                  'campaign_title': 'Kampanye Nyata API',
                  'payment_method': 'QRIS',
                  'is_success': true,
                },
              ],
              'pagination': {'current_page': 1, 'last_page': 1},
            }),
            200,
          );
        }

        if (path.endsWith('/operator/expenses')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'payout_id': 55,
                  'date': '12 Des 2026',
                  'time': '10:15',
                  'disbursement_method': 'Bank - BCA(VA)',
                  'campaign_title': 'Kampanye Nyata API',
                  'description': 'Beli sembako warga',
                  'amount': 1000000,
                  'status': 'disetujui',
                  'is_realized': true,
                },
              ],
            }),
            200,
          );
        }

        return http.Response('{}', 404);
      }),
    );

    fakeApi = OperatorApiService(client: httpClient);
  });

  testWidgets('DashboardPage renders live API data', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DashboardPage(apiService: fakeApi)),
    );
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('7.500.000'), findsOneWidget);
    expect(find.text('Kampanye Nyata API'), findsOneWidget);
  });

  testWidgets('ManajemenKampanyePage renders live campaigns from API', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ManajemenKampanyePage(apiService: fakeApi)),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 Kampanye'), findsOneWidget);
    expect(find.text('Kampanye Nyata API'), findsOneWidget);
  });

  testWidgets('PemasukanDanaPage renders anonymous donor & income summary from API', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PemasukanDanaPage(apiService: fakeApi)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hamba Allah'), findsOneWidget);
    expect(find.text('Rp250.000'), findsOneWidget);
    expect(find.text('Berhasil'), findsNWidgets(2));
  });

  testWidgets('CatatanPengeluaranPage renders expense record from API', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CatatanPengeluaranPage(apiService: fakeApi)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beli sembako warga'), findsOneWidget);
    expect(find.text('Bank - BCA(VA)'), findsOneWidget);
    expect(find.text('Disetujui'), findsOneWidget);
  });
}
