import 'dart:convert';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/core/services/token_storage.dart';
import 'package:benevo_mobile/features/auth/screens/login_screen.dart';
import 'package:benevo_operator/pages/profil_page.dart';
import 'package:benevo_operator/utils/operator_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late InMemoryTokenStorage storage;

  setUp(() async {
    storage = InMemoryTokenStorage();
    AuthSession.instance.configureForTesting(storage: storage);
    await AuthSession.instance.clear();
  });

  testWidgets(
      'Operator ProfilPage logout calls /api/logout, clears token, and returns to LoginScreen',
      (WidgetTester tester) async {
    var logoutCalled = false;
    await storage.writeToken('op-token-123');
    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        if (request.url.path.endsWith('/logout')) {
          logoutCalled = true;
          expect(request.headers['Authorization'], 'Bearer op-token-123');
          return http.Response(jsonEncode({'message': 'Logout berhasil'}), 200);
        }
        return http.Response('{}', 404);
      }),
    );
    AuthSession.instance.setSession(
      token: 'op-token-123',
      userId: 4,
      userName: 'Operator Asli',
      userEmail: 'operator@benevo.org',
      userRole: 'operator',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfilPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Operator Asli'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('operator_logout_button')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const ValueKey('operator_logout_confirm_button')));
    await tester.pumpAndSettle();

    expect(logoutCalled, isTrue);
    expect(AuthSession.instance.isLoggedIn, isFalse);
    expect(await storage.readToken(), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
      'Operator LoginScreen blocks login attempt when switched to Donatur tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: buildOperatorLoginScreen(),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('role_toggle_donatur')));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'budi@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pilih mode Operator dan gunakan akun dengan role operator.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
