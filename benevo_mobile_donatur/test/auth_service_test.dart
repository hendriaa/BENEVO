import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/auth_service.dart';

void main() {
  tearDown(() {
    AuthService.instance.clearSession();
    AuthService.instance.resetClient();
  });

  test('login stores token and user data on 200 response', () async {
    late Map<String, dynamic> sentBody;
    AuthService.instance.setClient(
      MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'message': 'Login berhasil.',
            'data': {
              'token': '1|abc123token',
              'token_type': 'Bearer',
              'user': {
                'user_id': 4,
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

    final user = await AuthService.instance.login(
      identifier: 'donatur@benevo.org',
      password: 'password123',
    );

    expect(sentBody['identifier'], 'donatur@benevo.org');
    expect(sentBody['password'], 'password123');
    expect(user.name, 'Hanzel Canary');
    expect(user.role, 'donatur');
    expect(AuthService.instance.isLoggedIn, isTrue);
    expect(AuthService.instance.token, '1|abc123token');
  });

  test('login throws AuthException on 401 invalid credentials', () async {
    AuthService.instance.setClient(
      MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Email/nomor handphone atau kata sandi salah.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await expectLater(
      () => AuthService.instance.login(
        identifier: 'salah@benevo.org',
        password: 'wrong',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Email/nomor handphone atau kata sandi salah.',
        ),
      ),
    );
    expect(AuthService.instance.isLoggedIn, isFalse);
  });

  test('logout sends bearer token and clears local session', () async {
    String? authHeader;
    String? logoutPath;

    AuthService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/login')) {
          return http.Response(
            jsonEncode({
              'message': 'Login berhasil.',
              'data': {
                'token': 'token-to-revoke',
                'token_type': 'Bearer',
                'user': {
                  'user_id': 4,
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
        logoutPath = request.url.path;
        authHeader = request.headers['Authorization'];
        return http.Response(
          jsonEncode({'message': 'Logout berhasil.'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await AuthService.instance.login(
      identifier: 'donatur@benevo.org',
      password: 'password123',
    );
    expect(AuthService.instance.isLoggedIn, isTrue);

    await AuthService.instance.logout();

    expect(logoutPath, endsWith('/api/logout'));
    expect(authHeader, 'Bearer token-to-revoke');
    expect(AuthService.instance.isLoggedIn, isFalse);
    expect(AuthService.instance.token, isNull);
    expect(AuthService.instance.currentUser, isNull);
  });

  test('register and updateProfile update session user', () async {
    AuthService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/register')) {
          return http.Response(
            jsonEncode({
              'message': 'Registrasi berhasil.',
              'data': {
                'token': 'reg-token-1',
                'token_type': 'Bearer',
                'user': {
                  'user_id': 9,
                  'name': 'Donatur Baru',
                  'email': 'baru@benevo.org',
                  'phone': '081233334444',
                  'role': 'donatur',
                  'is_active': true,
                },
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/api/profile')) {
          expect(request.headers['Authorization'], 'Bearer reg-token-1');
          return http.Response(
            jsonEncode({
              'message': 'Profil berhasil diperbarui.',
              'data': {
                'user_id': 9,
                'name': 'Donatur Update',
                'email': 'baru@benevo.org',
                'phone': '081255556666',
                'role': 'donatur',
                'is_active': true,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );

    final registered = await AuthService.instance.register(
      name: 'Donatur Baru',
      email: 'baru@benevo.org',
      phone: '081233334444',
      password: 'password123',
      passwordConfirmation: 'password123',
    );
    expect(registered.name, 'Donatur Baru');
    expect(AuthService.instance.token, 'reg-token-1');

    final updated = await AuthService.instance.updateProfile(
      name: 'Donatur Update',
      email: 'baru@benevo.org',
      phone: '081255556666',
      nik: '2171012345678901',
      gender: 'Perempuan',
      birthPlace: 'Kota Batam',
      birthDate: '15 July 2002',
    );
    expect(updated.name, 'Donatur Update');
    expect(updated.phone, '081255556666');
    expect(AuthService.instance.currentUser?.name, 'Donatur Update');
  });
}
