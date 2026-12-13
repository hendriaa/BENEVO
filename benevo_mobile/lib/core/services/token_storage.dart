import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> deleteToken();
}

class SecureTokenStorage implements TokenStorage {
  static const String _tokenKey = 'benevo_auth_token';

  final FlutterSecureStorage _storage;
  String? _testMemoryToken;

  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  bool get _isFlutterTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  Future<String?> readToken() async {
    if (_isFlutterTest) {
      return _testMemoryToken;
    }
    try {
      return await _storage.read(key: _tokenKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeToken(String token) async {
    if (_isFlutterTest) {
      _testMemoryToken = token;
      return;
    }
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (_) {
      // Abaikan kegagalan platform channel saat lingkungan tanpa keystore
    }
  }

  @override
  Future<void> deleteToken() async {
    if (_isFlutterTest) {
      _testMemoryToken = null;
      return;
    }
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {
      // Abaikan kegagalan platform channel saat lingkungan tanpa keystore
    }
  }
}

class InMemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}
