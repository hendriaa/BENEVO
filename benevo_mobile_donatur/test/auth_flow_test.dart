import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/auth_service.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_mobile/features/home/screens/dashboard_screen.dart';
import 'package:benevo_mobile/features/home/widgets/benevo_bottom_nav_bar.dart';

void main() {
  tearDown(() {
    AuthService.instance.clearSession();
    AuthService.instance.resetClient();
  });

  testWidgets('LoginScreen authenticates via API and navigates to DashboardScreen', (WidgetTester tester) async {
    AuthService.instance.setClient(
      MockClient((request) async {
        expect(request.url.path, endsWith('/api/login'));
        return http.Response(
          jsonEncode({
            'message': 'Login berhasil.',
            'data': {
              'token': 'token-donatur-123',
              'token_type': 'Bearer',
              'user': {
                'user_id': 10,
                'name': 'Hanzel Canary',
                'email': 'donatur@benevo.org',
                'phone': '081234567890',
                'role': 'donatur',
                'is_active': true,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'donatur@benevo.org');
    await tester.enterText(fields.at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Halo, Hanzel Canary'), findsOneWidget);
    expect(AuthService.instance.token, 'token-donatur-123');
  });

  testWidgets('LoginScreen displays server error when credentials are invalid', (WidgetTester tester) async {
    AuthService.instance.setClient(
      MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Email/nomor handphone atau kata sandi salah.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'donatur@benevo.org');
    await tester.enterText(fields.at(1), 'salah');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Email/nomor handphone atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('DashboardScreen logout calls API logout and returns to LoginScreen', (WidgetTester tester) async {
    bool logoutCalled = false;

    AuthService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/login')) {
          return http.Response(
            jsonEncode({
              'message': 'Login berhasil.',
              'data': {
                'token': 'token-to-logout',
                'token_type': 'Bearer',
                'user': {
                  'user_id': 10,
                  'name': 'Hanzel Canary',
                  'email': 'donatur@benevo.org',
                  'phone': '081234567890',
                  'role': 'donatur',
                  'is_active': true,
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/api/logout')) {
          logoutCalled = request.headers['Authorization'] == 'Bearer token-to-logout';
          return http.Response(
            jsonEncode({'message': 'Logout berhasil.'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );

    await AuthService.instance.login(
      identifier: 'donatur@benevo.org',
      password: 'password123',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(userName: 'Hanzel Canary', isAnonymous: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BenevoProfileIcon));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(logoutCalled, isTrue);
    expect(AuthService.instance.isLoggedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
