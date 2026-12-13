import 'dart:convert';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/core/services/authenticated_http_client.dart';
import 'package:benevo_mobile/core/services/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late InMemoryTokenStorage storage;

  setUp(() async {
    storage = InMemoryTokenStorage();
    AuthSession.instance.onSessionExpired = null;
    AuthSession.instance.configureForTesting(storage: storage);
    await AuthSession.instance.clear();
  });

  test('login persists token securely when rememberSession is true and validates role', () async {
    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        expect(request.url.path, endsWith('/login'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['role'], 'operator');

        return http.Response(
          jsonEncode({
            'token': 'op-secret-token',
            'user': {
              'user_id': 4,
              'name': 'Operator Benevo',
              'email': 'operator@benevo.org',
              'phone': '08123456789',
              'role': 'operator',
            },
          }),
          200,
        );
      }),
    );

    final result = await AuthSession.instance.login(
      'operator@benevo.org',
      'secret',
      expectedRole: 'operator',
      rememberSession: true,
    );

    expect(result.isSuccess, isTrue);
    expect(AuthSession.instance.token, 'op-secret-token');
    expect(AuthSession.instance.userPhone, '08123456789');
    expect(AuthSession.instance.isOperator, isTrue);
    expect(await storage.readToken(), 'op-secret-token');
  });

  test('restoreAndVerifySession validates token via /api/me and clears on 401 or wrong role', () async {
    await storage.writeToken('saved-op-token');

    // Valid operator session
    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        expect(request.url.path, endsWith('/me'));
        expect(request.headers['Authorization'], 'Bearer saved-op-token');
        return http.Response(
          jsonEncode({
            'user': {
              'user_id': 4,
              'name': 'Operator Verified',
              'email': 'operator@benevo.org',
              'phone': '0812999888',
              'role': 'operator',
            },
          }),
          200,
        );
      }),
    );

    final restored = await AuthSession.instance.restoreAndVerifySession(
      requiredRole: 'operator',
    );
    expect(restored, isTrue);
    expect(AuthSession.instance.userName, 'Operator Verified');
    expect(AuthSession.instance.userPhone, '0812999888');

    // Expired/invalid token -> 401 clears stored token
    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        return http.Response(jsonEncode({'message': 'Unauthenticated.'}), 401);
      }),
    );

    final expiredRestored = await AuthSession.instance.restoreAndVerifySession(
      requiredRole: 'operator',
    );
    expect(expiredRestored, isFalse);
    expect(AuthSession.instance.isLoggedIn, isFalse);
    expect(await storage.readToken(), isNull);

    // Donor token rejected when requiredRole is operator
    await storage.writeToken('donor-token');
    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        return http.Response(
          jsonEncode({
            'user': {
              'user_id': 1,
              'name': 'Budi',
              'email': 'budi@example.com',
              'role': 'donatur',
            },
          }),
          200,
        );
      }),
    );

    final wrongRole = await AuthSession.instance.restoreAndVerifySession(
      requiredRole: 'operator',
    );
    expect(wrongRole, isFalse);
    expect(await storage.readToken(), isNull);
  });

  test('AuthenticatedHttpClient clears session and triggers callback on 401', () async {
    var expiredTriggered = false;
    await storage.writeToken('expired-token');
    AuthSession.instance.setSession(
      token: 'expired-token',
      userId: 4,
      userName: 'Operator',
      userEmail: 'operator@benevo.org',
      userRole: 'operator',
    );
    AuthSession.instance.onSessionExpired = () {
      expiredTriggered = true;
    };

    final client = AuthenticatedHttpClient(
      clientFactory: () => MockClient((request) async {
        return http.Response(jsonEncode({'message': 'Unauthenticated.'}), 401);
      }),
    );

    await expectLater(
      client.getJson('/operator/me'),
      throwsA(isA<ApiUnauthorizedException>()),
    );

    expect(expiredTriggered, isTrue);
    expect(AuthSession.instance.isLoggedIn, isFalse);
    expect(await storage.readToken(), isNull);
  });

  test('logout calls /api/logout and deletes persisted token', () async {
    var logoutEndpointCalled = false;
    await storage.writeToken('active-token');
    AuthSession.instance.setSession(
      token: 'active-token',
      userId: 4,
      userName: 'Operator',
      userEmail: 'operator@benevo.org',
      userRole: 'operator',
    );

    AuthSession.instance.configureForTesting(
      storage: storage,
      httpClientFactory: () => MockClient((request) async {
        if (request.url.path.endsWith('/logout')) {
          logoutEndpointCalled = true;
          expect(request.headers['Authorization'], 'Bearer active-token');
          return http.Response(jsonEncode({'message': 'Logout berhasil'}), 200);
        }
        return http.Response('{}', 404);
      }),
    );

    await AuthSession.instance.logout();

    expect(logoutEndpointCalled, isTrue);
    expect(AuthSession.instance.isLoggedIn, isFalse);
    expect(await storage.readToken(), isNull);
  });
}
