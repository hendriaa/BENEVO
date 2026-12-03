import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';

class AuthUser {
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final bool isActive;
  final int totalDonated;
  final int campaignsSupported;

  const AuthUser({
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.isActive,
    this.totalDonated = 0,
    this.campaignsSupported = 0,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: json['phone'] as String?,
      role: (json['role'] as String?) ?? 'donatur',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      totalDonated: (json['total_donated'] as num?)?.toInt() ?? 0,
      campaignsSupported: (json['campaigns_supported'] as num?)?.toInt() ?? 0,
    );
  }
}

class AuthException implements Exception {
  final String message;
  final int? statusCode;

  const AuthException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  http.Client _client = http.Client();
  String? _token;
  AuthUser? _currentUser;

  String? get token => _token;
  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  void setClient(http.Client client) {
    _client = client;
  }

  void resetClient() {
    _client = http.Client();
  }

  void clearSession() {
    _token = null;
    _currentUser = null;
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/register');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'phone': (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
              'password': password,
              'password_confirmation': passwordConfirmation,
              'device_name': 'benevo_mobile',
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      final token = data['token'] as String?;
      final userJson = data['user'];

      if (token == null || token.isEmpty || userJson is! Map<String, dynamic>) {
        throw const AuthException('Format respons server tidak valid.');
      }

      final user = AuthUser.fromJson(userJson);
      _token = token;
      _currentUser = user;
      return user;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/login');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'identifier': identifier.trim(),
              'password': password,
              'device_name': 'benevo_mobile',
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {
      // Response bukan JSON valid
    }

    if (response.statusCode == 200) {
      final data = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      final token = data['token'] as String?;
      final userJson = data['user'];

      if (token == null || token.isEmpty || userJson is! Map<String, dynamic>) {
        throw const AuthException('Format respons server tidak valid.');
      }

      final user = AuthUser.fromJson(userJson);
      _token = token;
      _currentUser = user;
      return user;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<AuthUser> fetchProfile() async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const AuthException('Sesi login tidak ditemukan.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/me');

    http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $activeToken',
            },
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200) {
      final userJson = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      final user = AuthUser.fromJson(userJson);
      _currentUser = user;
      return user;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<AuthUser> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const AuthException('Sesi login tidak ditemukan.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/profile');

    http.Response response;
    try {
      response = await _client
          .put(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $activeToken',
            },
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'phone': (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200) {
      final userJson = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      final user = AuthUser.fromJson(userJson);
      _currentUser = user;
      return user;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<String?> sendPasswordResetOtp({required String identifier}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/forgot-password');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'identifier': identifier.trim()}),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200) {
      final data = body['data'];
      if (data is Map<String, dynamic> && data['debug_otp'] is String) {
        return data['debug_otp'] as String;
      }
      return null;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<void> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/verify-otp');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'identifier': identifier.trim(),
              'otp': otp.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200) {
      return;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/reset-password');

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'identifier': identifier.trim(),
              'otp': otp.trim(),
              'password': password,
              'password_confirmation': passwordConfirmation,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(
        'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    } catch (_) {
      throw const AuthException(
        'Terjadi kesalahan saat menghubungi server.',
      );
    }

    Map<String, dynamic> body = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        body = decoded;
      }
    } catch (_) {}

    if (response.statusCode == 200) {
      return;
    }

    throw AuthException(
      _extractErrorMessage(body, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  Future<void> logout() async {
    final activeToken = _token;
    try {
      if (activeToken != null && activeToken.isNotEmpty) {
        final uri = Uri.parse('${ApiConfig.baseUrl}/logout');
        await _client
            .post(
              uri,
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer $activeToken',
              },
            )
            .timeout(const Duration(seconds: 10));
      }
    } catch (_) {
      // Tetap bersihkan sesi lokal meskipun server gagal dihubungi.
    } finally {
      clearSession();
    }
  }

  String _extractErrorMessage(Map<String, dynamic> body, int statusCode) {
    final errors = body['errors'];
    if (errors is Map<String, dynamic>) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty && value.first is String) {
          return value.first as String;
        }
      }
    }
    final message = body['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return 'Gagal memproses autentikasi (kode $statusCode).';
  }
}
