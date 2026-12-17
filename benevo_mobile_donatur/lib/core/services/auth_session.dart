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
  bool get isRegisteredDonatur =>
      isLoggedIn &&
      (_userRole?.toLowerCase() == 'donatur' ||
          _userRole?.toLowerCase() == 'operator');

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
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/login');
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode({
              'identifier': email.trim(),
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic> decoded = {};
      try {
        if (response.body.isNotEmpty) {
          final parsed = jsonDecode(response.body);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          }
        }
      } catch (_) {}

      final Map<String, dynamic> payload =
          decoded['data'] is Map<String, dynamic> ? decoded['data'] as Map<String, dynamic> : decoded;
      final token = (payload['token'] ?? decoded['token']) as String?;

      if (response.statusCode == 200 && token != null && token.isNotEmpty) {
        final user = (payload['user'] as Map<String, dynamic>?) ??
            (decoded['user'] as Map<String, dynamic>?) ??
            {};
        final name = (user['name'] as String?) ?? 'Donatur';
        setSession(
          token: token,
          userId: (user['user_id'] as num?)?.toInt() ?? 0,
          userName: name,
          userEmail: (user['email'] as String?) ?? email.trim(),
          userRole: (user['role'] as String?) ?? 'donatur',
        );
        return AuthLoginResult.success(name);
      }

      String? extractedMessage;
      final errors = decoded['errors'];
      if (errors is Map<String, dynamic>) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty && value.first is String) {
            extractedMessage = value.first as String;
            break;
          }
        }
      }
      extractedMessage ??= decoded['message'] as String?;

      if (response.statusCode >= 500) {
        if (extractedMessage != null &&
            extractedMessage.trim().isNotEmpty &&
            extractedMessage.trim().toLowerCase() != 'server error' &&
            !extractedMessage.contains('SQLSTATE')) {
          return AuthLoginResult.failure(extractedMessage);
        }
        return AuthLoginResult.failure(
          'Terjadi gangguan pada server (kode ${response.statusCode}). Silakan coba lagi beberapa saat.',
        );
      }

      final message = (extractedMessage != null && extractedMessage.trim().isNotEmpty)
          ? extractedMessage
          : 'Email atau password salah (${response.statusCode})';
      return AuthLoginResult.failure(message);
    } catch (e) {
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

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/logout');
      await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $currentToken',
        },
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Abaikan error jaringan saat logout lokal
    }
  }
}
