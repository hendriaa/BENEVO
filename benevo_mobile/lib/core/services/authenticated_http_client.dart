import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_session.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? payload;

  const ApiException(
    this.message, {
    this.statusCode,
    this.payload,
  });

  @override
  String toString() => message;
}

class ApiUnauthorizedException extends ApiException {
  const ApiUnauthorizedException([
    super.message = 'Sesi Anda telah berakhir atau token tidak valid. Silakan masuk kembali.',
  ]) : super(statusCode: 401);
}

class AuthenticatedHttpClient {
  final AuthSession _session;
  final http.Client Function() _clientFactory;

  AuthenticatedHttpClient({
    AuthSession? session,
    http.Client Function()? clientFactory,
  })  : _session = session ?? AuthSession.instance,
        _clientFactory = clientFactory ?? http.Client.new;

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConfig.baseUrl}$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    Duration timeout = const Duration(seconds: 12),
  }) {
    return _requestJson(
      'GET',
      buildUri(path, queryParameters),
      timeout: timeout,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 12),
  }) {
    return _requestJson(
      'POST',
      buildUri(path),
      body: body,
      timeout: timeout,
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 12),
  }) {
    return _requestJson(
      'PATCH',
      buildUri(path),
      body: body,
      timeout: timeout,
    );
  }

  Future<Map<String, dynamic>> _requestJson(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    required Duration timeout,
  }) async {
    final token = _session.token;
    if (token == null || token.isEmpty) {
      await _session.handleUnauthorized();
      throw const ApiUnauthorizedException(
        'Anda belum masuk. Silakan masuk kembali.',
      );
    }

    final client = _clientFactory();
    try {
      final request = http.Request(method, uri);
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }

      final streamed = await client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed);

      Map<String, dynamic> decoded = {};
      if (response.body.isNotEmpty) {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      }

      if (response.statusCode == 401) {
        await _session.handleUnauthorized();
        throw ApiUnauthorizedException(
          (decoded['message'] as String?) ??
              'Sesi Anda telah berakhir. Silakan masuk kembali.',
        );
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      throw ApiException(
        (decoded['message'] as String?) ??
            'Permintaan gagal (${response.statusCode}).',
        statusCode: response.statusCode,
        payload: decoded,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server BENEVO habis waktu. Periksa koneksi Anda.',
      );
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server BENEVO (${ApiConfig.baseUrl}).',
      );
    } finally {
      client.close();
    }
  }
}
