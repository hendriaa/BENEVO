import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_config.dart';

class AuthUser {
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String? nik;
  final String? gender;
  final String? birthPlace;
  final String? birthDate;
  final String? avatar;
  final String role;
  final bool isActive;
  final int totalDonated;
  final int campaignsSupported;

  const AuthUser({
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.nik,
    this.gender,
    this.birthPlace,
    this.birthDate,
    this.avatar,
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
      nik: json['nik'] as String?,
      gender: json['gender'] as String?,
      birthPlace: json['birth_place'] as String?,
      birthDate: json['birth_date'] as String?,
      avatar: json['avatar'] as String?,
      role: (json['role'] as String?) ?? 'donatur',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      totalDonated: (json['total_donated'] as num?)?.toInt() ?? 0,
      campaignsSupported: (json['campaigns_supported'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'nik': nik,
      'gender': gender,
      'birth_place': birthPlace,
      'birth_date': birthDate,
      'avatar': avatar,
      'role': role,
      'is_active': isActive,
      'total_donated': totalDonated,
      'campaigns_supported': campaignsSupported,
    };
  }
}

class AuthException implements Exception {
  final String message;
  final int? statusCode;

  const AuthException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  http.Client _client = http.Client();
  bool _hasCustomClient = false;
  String? _token;
  AuthUser? _currentUser;

  http.Client get client => _client;
  String? get token => _token;
  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  bool get hasCustomClient => _hasCustomClient;

  void setClient(http.Client client) {
    _client = client;
    _hasCustomClient = true;
  }

  void resetClient() {
    _client = http.Client();
    _hasCustomClient = false;
  }

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    final savedUserJson = prefs.getString(_userKey);
    if (savedToken != null &&
        savedToken.isNotEmpty &&
        savedUserJson != null &&
        savedUserJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedUserJson);
        if (decoded is Map<String, dynamic>) {
          _token = savedToken;
          _currentUser = AuthUser.fromJson(decoded);
          notifyListeners();
        }
      } catch (_) {
        // Ignore corrupted local session
      }
    }
  }

  Future<void> _saveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_token != null && _currentUser != null) {
        await prefs.setString(_tokenKey, _token!);
        await prefs.setString(_userKey, jsonEncode(_currentUser!.toJson()));
      }
    } catch (_) {
      // Abaikan jika SharedPreferences belum tersedia (mis. saat unit test)
    }
  }

  void clearSession() {
    _token = null;
    _currentUser = null;
    notifyListeners();
    try {
      SharedPreferences.getInstance().then((prefs) {
        prefs.remove(_tokenKey);
        prefs.remove(_userKey);
      }).catchError((_) {});
    } catch (_) {}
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
      await _saveSession();
      notifyListeners();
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
      await _saveSession();
      notifyListeners();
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
      await _saveSession();
      notifyListeners();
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
    String? nik,
    String? gender,
    String? birthPlace,
    String? birthDate,
    Uint8List? avatarBytes,
    String? avatarFilename,
  }) async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const AuthException('Sesi login tidak ditemukan.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/profile');

    http.Response response;
    try {
      if (avatarBytes != null) {
        final request = http.MultipartRequest('POST', uri)
          ..headers['Accept'] = 'application/json'
          ..headers['Authorization'] = 'Bearer $activeToken'
          ..fields['name'] = name.trim()
          ..fields['email'] = email.trim();
        if (phone != null && phone.trim().isNotEmpty) {
          request.fields['phone'] = phone.trim();
        }
        if (nik != null && nik.trim().isNotEmpty) {
          request.fields['nik'] = nik.trim();
        }
        if (gender != null && gender.trim().isNotEmpty) {
          request.fields['gender'] = gender.trim();
        }
        if (birthPlace != null && birthPlace.trim().isNotEmpty) {
          request.fields['birth_place'] = birthPlace.trim();
        }
        if (birthDate != null && birthDate.trim().isNotEmpty) {
          request.fields['birth_date'] = birthDate.trim();
        }
        request.files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            avatarBytes,
            filename: avatarFilename ?? 'avatar.jpg',
          ),
        );
        final streamed = await request.send().timeout(const Duration(seconds: 20));
        response = await http.Response.fromStream(streamed);
      } else {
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
                'nik': (nik != null && nik.trim().isNotEmpty) ? nik.trim() : null,
                'gender': (gender != null && gender.trim().isNotEmpty) ? gender.trim() : null,
                'birth_place': (birthPlace != null && birthPlace.trim().isNotEmpty) ? birthPlace.trim() : null,
                'birth_date': (birthDate != null && birthDate.trim().isNotEmpty) ? birthDate.trim() : null,
              }),
            )
            .timeout(const Duration(seconds: 15));
      }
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
      await _saveSession();
      notifyListeners();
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
    if (statusCode >= 500) {
      if (message is String &&
          message.trim().isNotEmpty &&
          message.trim().toLowerCase() != 'server error' &&
          !message.contains('SQLSTATE')) {
        return message;
      }
      return 'Terjadi gangguan pada server (kode $statusCode). Silakan coba lagi beberapa saat.';
    }

    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return 'Gagal memproses autentikasi (kode $statusCode).';
  }
}
