import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/auth_service.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';

void main() {
  tearDown(() {
    AuthService.instance.clearSession();
    AuthService.instance.resetClient();
  });

  testWidgets('Dashboard card shows logged-in user name and dynamic donation stats',
      (WidgetTester tester) async {
    AuthService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/login')) {
          return http.Response(
            jsonEncode({
              'message': 'Login berhasil.',
              'data': {
                'token': 'token-123',
                'token_type': 'Bearer',
                'user': {
                  'user_id': 7,
                  'name': 'Siti Aisyah',
                  'email': 'siti@benevo.org',
                  'role': 'donatur',
                  'is_active': true,
                  'total_donated': 350000,
                  'campaigns_supported': 2,
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/api/me')) {
          return http.Response(
            jsonEncode({
              'data': {
                'user_id': 7,
                'name': 'Siti Aisyah',
                'email': 'siti@benevo.org',
                'role': 'donatur',
                'is_active': true,
                'total_donated': 350000,
                'campaigns_supported': 2,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );

    await AuthService.instance.login(
      identifier: 'siti@benevo.org',
      password: 'password123',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Siti Aisyah'), findsOneWidget);
    expect(find.text('Rp350.000'), findsOneWidget);
    expect(find.text('2 kampanye'), findsOneWidget);
  });

  testWidgets('Dashboard card shows Rp0 and 0 kampanye when user has no donations',
      (WidgetTester tester) async {
    AuthService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/login')) {
          return http.Response(
            jsonEncode({
              'message': 'Login berhasil.',
              'data': {
                'token': 'token-456',
                'token_type': 'Bearer',
                'user': {
                  'user_id': 8,
                  'name': 'Budi Santoso',
                  'email': 'budi@benevo.org',
                  'role': 'donatur',
                  'is_active': true,
                  'total_donated': 0,
                  'campaigns_supported': 0,
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/api/me')) {
          return http.Response(
            jsonEncode({
              'data': {
                'user_id': 8,
                'name': 'Budi Santoso',
                'email': 'budi@benevo.org',
                'role': 'donatur',
                'is_active': true,
                'total_donated': 0,
                'campaigns_supported': 0,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );

    await AuthService.instance.login(
      identifier: 'budi@benevo.org',
      password: 'password123',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
    expect(find.text('Rp0'), findsOneWidget);
    expect(find.text('0 kampanye'), findsOneWidget);
  });
}
