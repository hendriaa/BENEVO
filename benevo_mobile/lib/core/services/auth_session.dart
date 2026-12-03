import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

class AuthLoginResult {
  final bool isSuccess;
  final String? userName;
  final String? errorMessage;

  const AuthLoginResult._({
    required this.isSuccess,
    this.userName,
    this.errorMessage,
  });

  factory AuthLoginResult.success(String userName) => AuthLoginResult._(
        isSuccess: true,
        userName: userName,
      );

  factory AuthLoginResult.failure(String message) => AuthLoginResult._(
        isSuccess: false,
        errorMessage: message,
      );
}

class AuthSession extends ChangeNotifier {
  AuthSession._();

  static final AuthSession instance = AuthSession._();

  String? _token;
  int? _userId;
  String? _userName;
  String? _userEmail;
  String? _userRole;

  String? get token => _token;
  int? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userRole => _userRole;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  void setSession({
    required String token,
    required int userId,
    required String userName,
    required String userEmail,
    String userRole = 'donatur',
  }) {
    _token = token;
    _userId = userId;
    _userName = userName;
    _userEmail = userEmail;
    _userRole = userRole;
    notifyListeners();
  }

  void clear() {
    _token = null;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _userRole = null;
    notifyListeners();
  }

  Future<AuthLoginResult> login(String email, String password) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/login');
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      request.write(jsonEncode({
        'email': email.trim(),
        'password': password,
      }));

      final response = await request.close();
      final body = await utf8.decodeStream(response);
      final Map<String, dynamic> decoded =
          body.isNotEmpty ? (jsonDecode(body) as Map<String, dynamic>) : {};

      if (response.statusCode == 200 && decoded['token'] != null) {
        final user = (decoded['user'] as Map<String, dynamic>?) ?? {};
        final name = (user['name'] as String?) ?? 'Donatur';
        setSession(
          token: decoded['token'] as String,
          userId: (user['user_id'] as num?)?.toInt() ?? 0,
          userName: name,
          userEmail: (user['email'] as String?) ?? email.trim(),
          userRole: (user['role'] as String?) ?? 'donatur',
        );
        return AuthLoginResult.success(name);
      }

      final message = (decoded['message'] as String?) ??
          'Email atau password salah (${response.statusCode})';
      return AuthLoginResult.failure(message);
    } catch (e) {
      return AuthLoginResult.failure(
        'Tidak dapat terhubung ke server BENEVO (${ApiConfig.baseUrl}).',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<void> logout() async {
    final currentToken = _token;
    clear();

    if (currentToken == null || currentToken.isEmpty) {
      return;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/logout');
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $currentToken');
      await request.close();
    } catch (_) {
      // Abaikan error jaringan saat logout lokal
    } finally {
      client.close(force: true);
    }
  }
}
