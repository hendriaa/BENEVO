import 'dart:convert';
import 'dart:io';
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

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.openUrl(method, uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');

      if (body != null) {
        request.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
        request.write(jsonEncode(body));
      }

      final response = await request.close();
      final responseBody = await utf8.decodeStream(response);
      final Map<String, dynamic> decoded = responseBody.isNotEmpty
          ? (jsonDecode(responseBody) as Map<String, dynamic>)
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
      client.close(force: true);
    }
  }
}
