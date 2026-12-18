import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';
import 'auth_service.dart';
import 'auth_session.dart';

class ApiCategory {
  final int categoryId;
  final String categoryName;
  final String? description;

  const ApiCategory({
    required this.categoryId,
    required this.categoryName,
    this.description,
  });

  factory ApiCategory.fromJson(Map<String, dynamic> json) {
    return ApiCategory(
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      categoryName: (json['category_name'] as String?) ?? '',
      description: json['description'] as String?,
    );
  }
}

class ApiCampaignItem {
  final int campaignId;
  final String title;
  final String status;
  final String? coverImageUrl;
  final int? categoryId;
  final String? categoryName;
  final String? penggalang;
  final String? operatorRole;
  final int targetAmount;
  final int danaTerkumpul;
  final int persentase;
  final int jumlahDonatur;
  final int? sisaHari;

  const ApiCampaignItem({
    required this.campaignId,
    required this.title,
    this.status = 'active',
    this.coverImageUrl,
    this.categoryId,
    this.categoryName,
    this.penggalang,
    this.operatorRole,
    required this.targetAmount,
    required this.danaTerkumpul,
    required this.persentase,
    required this.jumlahDonatur,
    this.sisaHari,
  });

  factory ApiCampaignItem.fromJson(Map<String, dynamic> json) {
    return ApiCampaignItem(
      campaignId: (json['campaign_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'active',
      coverImageUrl: json['cover_image_url'] as String?,
      categoryId: (json['category_id'] as num?)?.toInt(),
      categoryName: json['category_name'] as String?,
      penggalang: json['penggalang'] as String?,
      operatorRole: json['operator_role'] as String?,
      targetAmount: (json['target_amount'] as num?)?.toInt() ?? 0,
      danaTerkumpul: (json['dana_terkumpul'] as num?)?.toInt() ?? 0,
      persentase: (json['persentase'] as num?)?.toInt() ?? 0,
      jumlahDonatur: (json['jumlah_donatur'] as num?)?.toInt() ?? 0,
      sisaHari: (json['sisa_hari'] as num?)?.toInt(),
    );
  }
}

class ApiPayoutItem {
  final int payoutId;
  final String recipientName;
  final int amount;
  final String? description;
  final String? paidAt;

  const ApiPayoutItem({
    required this.payoutId,
    required this.recipientName,
    required this.amount,
    this.description,
    this.paidAt,
  });

  factory ApiPayoutItem.fromJson(Map<String, dynamic> json) {
    return ApiPayoutItem(
      payoutId: (json['payout_id'] as num?)?.toInt() ?? 0,
      recipientName: (json['recipient_name'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      description: json['description'] as String?,
      paidAt: json['paid_at'] as String?,
    );
  }
}

class ApiCampaignDetail {
  final int campaignId;
  final String title;
  final String description;
  final String? coverImageUrl;
  final String status;
  final String? categoryName;
  final String? penggalang;
  final int targetAmount;
  final int danaTerkumpul;
  final int persentase;
  final int jumlahDonatur;
  final int jumlahPencairan;
  final String? startDate;
  final String? endDate;
  final int? sisaHari;

  const ApiCampaignDetail({
    required this.campaignId,
    required this.title,
    required this.description,
    this.coverImageUrl,
    required this.status,
    this.categoryName,
    this.penggalang,
    required this.targetAmount,
    required this.danaTerkumpul,
    required this.persentase,
    required this.jumlahDonatur,
    required this.jumlahPencairan,
    this.startDate,
    this.endDate,
    this.sisaHari,
  });

  factory ApiCampaignDetail.fromJson(Map<String, dynamic> json) {
    final categoryMap = json['category'];
    return ApiCampaignDetail(
      campaignId: (json['campaign_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      coverImageUrl: json['cover_image_url'] as String?,
      status: (json['status'] as String?) ?? 'active',
      categoryName: categoryMap is Map<String, dynamic>
          ? categoryMap['category_name'] as String?
          : null,
      penggalang: json['penggalang'] as String?,
      targetAmount: (json['target_amount'] as num?)?.toInt() ?? 0,
      danaTerkumpul: (json['dana_terkumpul'] as num?)?.toInt() ?? 0,
      persentase: (json['persentase'] as num?)?.toInt() ?? 0,
      jumlahDonatur: (json['jumlah_donatur'] as num?)?.toInt() ?? 0,
      jumlahPencairan: (json['jumlah_pencairan'] as num?)?.toInt() ?? 0,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      sisaHari: (json['sisa_hari'] as num?)?.toInt(),
    );
  }
}

class ApiCampaignShare {
  final int campaignId;
  final String shareCode;
  final String shareUrl;
  final String appLink;
  final int clickCount;

  const ApiCampaignShare({
    required this.campaignId,
    required this.shareCode,
    required this.shareUrl,
    required this.appLink,
    required this.clickCount,
  });

  factory ApiCampaignShare.fromJson(Map<String, dynamic> json) {
    return ApiCampaignShare(
      campaignId: (json['campaign_id'] as num?)?.toInt() ?? 0,
      shareCode: (json['share_code'] as String?) ?? '',
      shareUrl: (json['share_url'] as String?) ?? '',
      appLink: (json['app_link'] as String?) ?? '',
      clickCount: (json['click_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class CampaignService {
  CampaignService._();

  static final CampaignService instance = CampaignService._();

  http.Client _client = http.Client();

  void setClient(http.Client client) {
    _client = client;
  }

  void resetClient() {
    _client = http.Client();
  }

  Future<List<ApiCategory>> getCategories() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/categories');
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat kategori (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final list = (decoded is Map<String, dynamic> ? decoded['data'] : null) as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ApiCategory.fromJson)
        .toList();
  }

  Future<List<ApiCampaignItem>> getCampaigns({
    int? kategori,
    String? kategoriName,
    String? cari,
    String urutkan = 'terbaru',
    String? status,
    String? kondisi,
    String? penggalang,
    int limit = 20,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'urutkan': urutkan,
      'limit': limit.toString(),
      'page': page.toString(),
    };
    if (kategori != null) {
      queryParams['kategori'] = kategori.toString();
    } else if (kategoriName != null && kategoriName.trim().isNotEmpty) {
      queryParams['kategori'] = kategoriName.trim();
    }
    if (cari != null && cari.trim().isNotEmpty) {
      queryParams['cari'] = cari.trim();
    }
    if (status != null && status.trim().isNotEmpty) {
      queryParams['status'] = status.trim();
    }
    if (kondisi != null && kondisi.trim().isNotEmpty) {
      queryParams['kondisi'] = kondisi.trim();
    }
    if (penggalang != null && penggalang.trim().isNotEmpty) {
      queryParams['penggalang'] = penggalang.trim();
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/campaigns')
        .replace(queryParameters: queryParams);

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat daftar kampanye (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final list = (decoded is Map<String, dynamic> ? decoded['data'] : null) as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ApiCampaignItem.fromJson)
        .toList();
  }

  Future<ApiCampaignDetail> getCampaignDetail(int campaignId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/campaigns/$campaignId');
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat detail kampanye (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final data = (decoded is Map<String, dynamic> ? decoded['data'] : null);
    if (data is! Map<String, dynamic>) {
      throw Exception('Format detail kampanye tidak valid');
    }
    return ApiCampaignDetail.fromJson(data);
  }

  Future<List<ApiPayoutItem>> getPenggunaanDana(int campaignId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/campaigns/$campaignId/penggunaan-dana');
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat rincian penggunaan dana (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final list = (decoded is Map<String, dynamic> ? decoded['data'] : null) as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ApiPayoutItem.fromJson)
        .toList();
  }

  Future<void> reportCampaign({
    required int campaignId,
    required String reason,
    String? description,
  }) async {
    final token = AuthService.instance.token ?? AuthSession.instance.token;
    if (token == null || token.isEmpty) {
      throw Exception('Silakan login terlebih dahulu untuk melaporkan kampanye.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/campaigns/$campaignId/report');
    final response = await _client
        .post(
          uri,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'reason': reason,
            'description': description,
          }),
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 201 && response.statusCode != 200) {
      String message = 'Gagal mengirim laporan (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw Exception(message);
    }
  }

  Future<ApiCampaignShare> getOrCreateShareLink(int campaignId) async {
    final token = AuthService.instance.token ?? AuthSession.instance.token;
    final uri = Uri.parse('${ApiConfig.baseUrl}/campaigns/$campaignId/share');
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final response = await _client
        .post(uri, headers: headers)
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200 && response.statusCode != 201) {
      String message = 'Gagal membuat link berbagi (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw Exception(message);
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw Exception('Format link berbagi tidak valid');
    }
    return ApiCampaignShare.fromJson(data);
  }

  Future<ApiCampaignDetail> getCampaignByShareCode(String shareCode) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/share/$shareCode');
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      String message = 'Link kampanye tidak ditemukan (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] is String) {
          message = decoded['message'] as String;
        }
      } catch (_) {}
      throw Exception(message);
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw Exception('Format detail kampanye tidak valid');
    }
    return ApiCampaignDetail.fromJson(data);
  }
}
