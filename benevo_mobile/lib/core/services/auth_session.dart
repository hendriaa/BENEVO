import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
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
    final uri = Uri.parse('${ApiConfig.baseUrl}/login');
    try {
      final response = await http
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('[AuthSession.login] POST $uri -> ${response.statusCode}');
      final Map<String, dynamic> decoded =
          response.body.isNotEmpty ? (jsonDecode(response.body) as Map<String, dynamic>) : {};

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
      debugPrint('[AuthSession.login] ERROR $uri -> $e');
      return AuthLoginResult.failure(
        'Tidak dapat terhubung ke server BENEVO (${ApiConfig.baseUrl}).',
      );
    }
  }

  Future<void> logout() async {
    final currentToken = _token;
    clear();

    if (currentToken == null || currentToken.isEmpty) {
      return;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/logout');
    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $currentToken',
            },
          )
          .timeout(const Duration(seconds: 5));
      debugPrint('[AuthSession.logout] POST $uri -> ${response.statusCode}');
    } catch (e) {
      debugPrint('[AuthSession.logout] ERROR $uri -> $e');
    }
  }
}
