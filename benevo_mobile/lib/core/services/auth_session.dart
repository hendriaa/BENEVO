import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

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
  AuthSession._({
    TokenStorage? storage,
    http.Client Function()? httpClientFactory,
  })  : _storage = storage ?? SecureTokenStorage(),
        _httpClientFactory = httpClientFactory ?? http.Client.new;

  static final AuthSession instance = AuthSession._();

  TokenStorage _storage;
  http.Client Function() _httpClientFactory;

  String? _token;
  int? _userId;
  String? _userName;
  String? _userEmail;
  String? _userPhone;
  String? _userRole;
  bool _isRestoring = false;

  VoidCallback? onSessionExpired;

  String? get token => _token;
  int? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;
  String? get userRole => _userRole;
  bool get isRestoring => _isRestoring;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  bool get isRegisteredDonatur =>
      isLoggedIn &&
      (_userRole?.toLowerCase() == 'donatur' ||
          _userRole?.toLowerCase() == 'operator');
  bool get isOperator =>
      isLoggedIn && _userRole?.toLowerCase() == 'operator';

  @visibleForTesting
  void configureForTesting({
    TokenStorage? storage,
    http.Client Function()? httpClientFactory,
  }) {
    if (storage != null) _storage = storage;
    if (httpClientFactory != null) _httpClientFactory = httpClientFactory;
  }

  void setSession({
    required String token,
    required int userId,
    required String userName,
    required String userEmail,
    String? userPhone,
    String userRole = 'donatur',
  }) {
    _token = token;
    _userId = userId;
    _userName = userName;
    _userEmail = userEmail;
    _userPhone = userPhone;
    _userRole = userRole;
    notifyListeners();
  }

  Future<void> clear({bool clearPersistedToken = true}) async {
    _token = null;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _userPhone = null;
    _userRole = null;
    notifyListeners();
    if (clearPersistedToken) {
      await _storage.deleteToken();
    }
  }

  Future<void> handleUnauthorized() async {
    final hadToken = _token != null && _token!.isNotEmpty;
    await clear(clearPersistedToken: true);
    if (hadToken) {
      onSessionExpired?.call();
    }
  }

  Future<AuthLoginResult> login(
    String email,
    String password, {
    String? expectedRole,
    bool rememberSession = true,
  }) async {
    final client = _httpClientFactory();
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/login');

      final requestBody = <String, dynamic>{
        'email': email.trim(),
        'password': password,
      };

      if (expectedRole != null) {
        requestBody['role'] = expectedRole;
      }

      final response = await client
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> decoded = response.body.isNotEmpty
          ? (jsonDecode(response.body) as Map<String, dynamic>)
          : {};

      if (response.statusCode == 200 && decoded['token'] != null) {
        final user = (decoded['user'] as Map<String, dynamic>?) ?? {};
        final actualRole = (user['role'] as String?)?.toLowerCase();

        // Jangan simpan sesi jika role akun tidak sesuai.
        if (expectedRole != null && actualRole != expectedRole.toLowerCase()) {
          return AuthLoginResult.failure(
            'Jenis akun tidak sesuai dengan pilihan login.',
          );
        }

        final token = decoded['token'] as String;
        final name = (user['name'] as String?) ?? 'Donatur';

        setSession(
          token: token,
          userId: (user['user_id'] as num?)?.toInt() ?? 0,
          userName: name,
          userEmail: (user['email'] as String?) ?? email.trim(),
          userPhone: user['phone'] as String?,
          userRole: actualRole ?? 'donatur',
        );

        if (rememberSession) {
          await _storage.writeToken(token);
        } else {
          await _storage.deleteToken();
        }

        return AuthLoginResult.success(name);
      }

      final message = (decoded['message'] as String?) ??
          'Email atau password salah (${response.statusCode})';

      return AuthLoginResult.failure(message);
    } catch (_) {
      return AuthLoginResult.failure(
        'Tidak dapat terhubung ke server BENEVO (${ApiConfig.baseUrl}).',
      );
    } finally {
      client.close();
    }
  }

  /// Memulihkan token yang tersimpan dan memvalidasinya melalui endpoint /api/me.
  Future<bool> restoreAndVerifySession({String? requiredRole}) async {
    _isRestoring = true;
    notifyListeners();

    final client = _httpClientFactory();
    try {
      final storedToken = _token ?? await _storage.readToken();
      if (storedToken == null || storedToken.isEmpty) {
        await clear(clearPersistedToken: false);
        return false;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/me');
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $storedToken',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final user = (decoded['user'] as Map<String, dynamic>?) ?? {};
        final actualRole = (user['role'] as String?)?.toLowerCase();

        if (requiredRole != null && actualRole != requiredRole.toLowerCase()) {
          await clear(clearPersistedToken: true);
          return false;
        }

        setSession(
          token: storedToken,
          userId: (user['user_id'] as num?)?.toInt() ?? 0,
          userName: (user['name'] as String?) ?? 'Pengguna',
          userEmail: (user['email'] as String?) ?? '',
          userPhone: user['phone'] as String?,
          userRole: actualRole ?? 'donatur',
        );
        return true;
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        await clear(clearPersistedToken: true);
        return false;
      }

      await clear(clearPersistedToken: false);
      return false;
    } catch (_) {
      await clear(clearPersistedToken: false);
      return false;
    } finally {
      _isRestoring = false;
      notifyListeners();
      client.close();
    }
  }

  /// Memperbarui profil dan memastikan sesi masih valid melalui /api/me.
  Future<bool> fetchMe({String? requiredRole}) async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty) {
      return false;
    }

    final client = _httpClientFactory();
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/me');
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $activeToken',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final user = (decoded['user'] as Map<String, dynamic>?) ?? {};
        final actualRole = (user['role'] as String?)?.toLowerCase();

        if (requiredRole != null && actualRole != requiredRole.toLowerCase()) {
          await handleUnauthorized();
          return false;
        }

        setSession(
          token: activeToken,
          userId: (user['user_id'] as num?)?.toInt() ?? 0,
          userName: (user['name'] as String?) ?? (_userName ?? 'Pengguna'),
          userEmail: (user['email'] as String?) ?? (_userEmail ?? ''),
          userPhone: user['phone'] as String?,
          userRole: actualRole ?? (_userRole ?? 'donatur'),
        );
        return true;
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        await handleUnauthorized();
        return false;
      }

      return false;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  Future<void> logout() async {
    final currentToken = _token ?? await _storage.readToken();
    await clear(clearPersistedToken: true);

    if (currentToken == null || currentToken.isEmpty) {
      return;
    }

    final client = _httpClientFactory();
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/logout');
      await client.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $currentToken',
        },
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Abaikan error jaringan saat logout lokal karena token lokal sudah dihapus
    } finally {
      client.close();
    }
  }
}
