import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../../core/services/auth_service.dart';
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

  String? get _token =>
      _tokenProvider?.call() ??
      AuthSession.instance.token ??
      AuthService.instance.token;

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

    final bool useSharedMockClient = AuthService.instance.hasCustomClient;
    final client =
        useSharedMockClient ? AuthService.instance.client : http.Client();
    try {
      final request = http.Request(method, uri);
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';

      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }

      final streamedResponse =
          await client.send(request).timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic> decoded = response.body.isNotEmpty
          ? (jsonDecode(response.body) as Map<String, dynamic>)
          : {};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final errorMessage = (decoded['message'] as String?) ??
          'Gagal memuat data notifikasi (${response.statusCode}).';
      throw NotificationApiException(errorMessage, statusCode: response.statusCode);
    } on NotificationApiException {
      rethrow;
    } catch (e) {
      throw NotificationApiException(
        'Gagal terhubung ke server API (${ApiConfig.baseUrl}).',
      );
    } finally {
      if (!useSharedMockClient) {
        client.close();
      }
    }
  }
}
