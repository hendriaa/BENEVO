import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../../core/services/auth_session.dart';
import '../models/notification_item_model.dart';

class NotificationApiException implements Exception {
  final String message;
  final int? statusCode;

  const NotificationApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class NotificationApiService {
  final String? Function()? _tokenProvider;

  NotificationApiService({String? Function()? tokenProvider})
      : _tokenProvider = tokenProvider;

  String? get _token => _tokenProvider != null
      ? _tokenProvider!()
      : AuthSession.instance.token;

  Future<NotificationPageResult> fetchNotifications({
    String category = 'semua',
    int page = 1,
    int perPage = 15,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications').replace(
      queryParameters: {
        'category': category,
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
    );

    final json = await _sendJsonRequest('GET', uri);
    return NotificationPageResult.fromJson(json);
  }

  Future<NotificationItemModel> fetchNotificationDetail(int notificationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications/$notificationId');
    final json = await _sendJsonRequest('GET', uri);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return NotificationItemModel.fromJson(data);
  }

  Future<NotificationItemModel> markAsRead(int notificationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications/$notificationId/read');
    final json = await _sendJsonRequest('PATCH', uri);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return NotificationItemModel.fromJson(data);
  }

  Future<NotificationItemModel> markAsUnread(int notificationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications/$notificationId/unread');
    final json = await _sendJsonRequest('PATCH', uri);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return NotificationItemModel.fromJson(data);
  }

  Future<int> markAllAsRead({String category = 'semua'}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications/read-all');
    final json = await _sendJsonRequest('PATCH', uri, body: {'category': category});
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> fetchUnreadCount() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/notifications/unread-count');
    return _sendJsonRequest('GET', uri);
  }

  Future<Map<String, dynamic>> _sendJsonRequest(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    final token = _token;
    if (token == null || token.isEmpty) {
      throw const NotificationApiException(
        'Silakan masuk terlebih dahulu untuk melihat notifikasi Anda.',
        statusCode: 401,
      );
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }

    try {
      final http.Response response;
      if (method.toUpperCase() == 'PATCH') {
        response = await http
            .patch(
              uri,
              headers: headers,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(const Duration(seconds: 12));
      } else {
        response = await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 12));
      }

      debugPrint('[NotificationApi] $method $uri -> ${response.statusCode}');

      Map<String, dynamic> decoded = {};
      if (response.body.isNotEmpty) {
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          } else {
            throw const FormatException('Response JSON bukan objek.');
          }
        } on FormatException catch (e, st) {
          debugPrint(
            '[NotificationApi] PARSE ERROR $method $uri (${response.statusCode}): $e\n$st',
          );
          if (response.statusCode >= 500) {
            throw NotificationApiException(
              'Terjadi kesalahan pada server (${response.statusCode}).',
              statusCode: response.statusCode,
            );
          }
          if (response.statusCode == 401) {
            throw const NotificationApiException(
              'Sesi login tidak valid atau telah berakhir (401). Silakan masuk kembali.',
              statusCode: 401,
            );
          }
          throw NotificationApiException(
            'Gagal memproses respons server (${response.statusCode}).',
            statusCode: response.statusCode,
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final backendMsg = decoded['message'] as String?;
      debugPrint(
        '[NotificationApi] HTTP ERROR $method $uri (${response.statusCode}): ${backendMsg ?? response.body}',
      );

      if (response.statusCode == 401) {
        throw NotificationApiException(
          backendMsg ??
              'Sesi login tidak valid atau telah berakhir (401). Silakan masuk kembali.',
          statusCode: 401,
        );
      }

      if (response.statusCode >= 500) {
        throw NotificationApiException(
          backendMsg ?? 'Terjadi kesalahan pada server (${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      throw NotificationApiException(
        backendMsg ?? 'Gagal memuat data notifikasi (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on NotificationApiException {
      rethrow;
    } catch (e, st) {
      debugPrint('[NotificationApi] NETWORK ERROR $method $uri -> $e\n$st');
      throw NotificationApiException(
        'Gagal terhubung ke server API (${ApiConfig.baseUrl}).',
      );
    }
  }
}
