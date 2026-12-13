import 'dart:convert';
import 'dart:io';
import 'package:benevo_mobile/core/config/api_config.dart';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/core/services/authenticated_http_client.dart';
import 'package:http/http.dart' as http;
import '../models/campaign_management_item.dart';
import '../models/campaign_submission_data.dart';
import '../models/disbursement_request.dart';
import '../models/expense_record_item.dart';
import '../models/fund_income_item.dart';
import '../models/medical_submission_data.dart';
import '../models/operator_dashboard_data.dart';

class OperatorCategoryItem {
  final int categoryId;
  final String categoryName;
  final String? description;

  const OperatorCategoryItem({
    required this.categoryId,
    required this.categoryName,
    this.description,
  });

  factory OperatorCategoryItem.fromJson(Map<String, dynamic> json) {
    return OperatorCategoryItem(
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      categoryName: (json['category_name'] as String?) ?? 'Lainnya',
      description: json['description'] as String?,
    );
  }
}

class OperatorNotificationModel {
  final int notificationId;
  final String title;
  final String message;
  final String notificationType;
  final String timeAgo;
  final int? relatedCampaignId;
  final int? relatedPayoutId;
  final String targetType;
  bool isRead;

  OperatorNotificationModel({
    required this.notificationId,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.timeAgo,
    this.relatedCampaignId,
    this.relatedPayoutId,
    required this.targetType,
    required this.isRead,
  });

  factory OperatorNotificationModel.fromJson(Map<String, dynamic> json) {
    return OperatorNotificationModel(
      notificationId: (json['notification_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      notificationType: (json['notification_type'] as String?) ?? '',
      timeAgo: (json['time_ago'] as String?) ?? '-',
      relatedCampaignId: (json['related_campaign_id'] as num?)?.toInt(),
      relatedPayoutId: (json['related_payout_id'] as num?)?.toInt(),
      targetType: (json['target_type'] as String?) ?? 'general',
      isRead: (json['is_read'] as bool?) ?? false,
    );
  }
}

class OperatorNotificationsResult {
  final List<OperatorNotificationModel> items;
  final int unreadCount;

  const OperatorNotificationsResult({
    required this.items,
    required this.unreadCount,
  });
}

class OperatorIncomesResult {
  final List<FundIncomeItem> items;
  final int successCount;
  final int failedCount;
  final int currentPage;
  final int lastPage;
  final List<String> campaignOptions;
  final List<String> paymentMethodOptions;

  const OperatorIncomesResult({
    required this.items,
    required this.successCount,
    required this.failedCount,
    required this.currentPage,
    required this.lastPage,
    required this.campaignOptions,
    required this.paymentMethodOptions,
  });
}

class OperatorApiService {
  OperatorApiService({
    AuthenticatedHttpClient? client,
    AuthSession? session,
  })  : _session = session ?? AuthSession.instance,
        _client = client ?? AuthenticatedHttpClient(session: session);

  final AuthSession _session;
  final AuthenticatedHttpClient _client;

  static final OperatorApiService instance = OperatorApiService();

  Future<OperatorDashboardData> fetchDashboard() async {
    final json = await _client.getJson('/operator/dashboard');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return OperatorDashboardData.fromJson(data);
  }

  Future<List<OperatorCategoryItem>> fetchCategories() async {
    final json = await _client.getJson('/categories');
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(OperatorCategoryItem.fromJson)
        .toList();
  }

  Future<List<CampaignManagementItem>> fetchCampaigns({
    String? category,
    String? status,
  }) async {
    final query = <String, String>{'per_page': '100'};
    if (category != null && category.isNotEmpty) {
      query['category'] = category;
    }
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final json = await _client.getJson('/operator/campaigns', queryParameters: query);
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(CampaignManagementItem.fromJson)
        .toList();
  }

  Future<CampaignManagementItem> fetchCampaignDetail(int campaignId) async {
    final json = await _client.getJson('/operator/campaigns/$campaignId');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return CampaignManagementItem.fromJson(data);
  }

  Future<CampaignManagementItem> updateCampaignDetail(
    int campaignId, {
    required String description,
    required String startDateIso,
    required String endDateIso,
  }) async {
    final json = await _client.patchJson(
      '/operator/campaigns/$campaignId',
      body: {
        'description': description,
        'start_date': startDateIso,
        'end_date': endDateIso,
      },
    );
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return CampaignManagementItem.fromJson(data);
  }

  Future<CampaignSubmissionData> submitRegularCampaign({
    required CampaignSubmissionData submission,
    String? thumbnailFilePath,
    List<String> documentFilePaths = const [],
  }) async {
    final fields = <String, String>{
      'category_name': submission.category.name,
      'title': submission.title,
      'description': submission.narrative,
      'target_amount': submission.targetAmount.toString(),
      'start_date': _toIsoDate(submission.startDate),
      'end_date': _toIsoDate(submission.endDate),
      'location': submission.location,
      'beneficiary_name': submission.recipient,
      'is_medical': '0',
      'bank_name': submission.bankName,
      'account_number': submission.virtualAccountNumber,
      'account_holder_name': submission.accountHolderName,
      'expense_plans': jsonEncode(
        submission.expensePlans
            .map((e) => {'title': e.title, 'amount': e.amount})
            .toList(),
      ),
    };

    final files = <http.MultipartFile>[];
    if (thumbnailFilePath != null && thumbnailFilePath.isNotEmpty) {
      files.add(await http.MultipartFile.fromPath('thumbnail', thumbnailFilePath));
    }
    for (final path in documentFilePaths) {
      if (path.isNotEmpty) {
        files.add(await http.MultipartFile.fromPath('documents[]', path));
      }
    }

    final json = await _sendMultipart('/operator/campaigns', fields, files);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return CampaignSubmissionData(
      category: submission.category,
      title: (data['title'] as String?) ?? submission.title,
      summaryTitle: (data['title'] as String?) ?? submission.summaryTitle,
      targetAmountFormatted: submission.targetAmountFormatted,
      targetAmount: (data['target_amount'] as num?)?.toInt() ?? submission.targetAmount,
      startDate: (data['start_date'] as String?) ?? submission.startDate,
      endDate: (data['end_date'] as String?) ?? submission.endDate,
      durationDays: submission.durationDays,
      location: (data['location'] as String?) ?? submission.location,
      recipient: (data['beneficiary_name'] as String?) ?? submission.recipient,
      narrative: (data['description'] as String?) ?? submission.narrative,
      expensePlans: submission.expensePlans,
      thumbnailName: submission.thumbnailName,
      documents: submission.documents,
      photoCount: submission.photoCount,
      submittedAt: _formatNowIndo(),
      bankName: submission.bankName,
      virtualAccountNumber: submission.virtualAccountNumber,
      accountHolderName: submission.accountHolderName,
      previewPhotoAssets: submission.previewPhotoAssets,
    );
  }

  Future<MedicalSubmissionData> submitMedicalCampaign({
    required MedicalSubmissionData submission,
    String? thumbnailFilePath,
    List<String> documentFilePaths = const [],
    List<String> patientPhotoPaths = const [],
  }) async {
    final categoryName = submission.patientType == 'Dewasa'
        ? 'Bantuan & Medis'
        : 'Balita & Anak Sakit';

    final fields = <String, String>{
      'category_name': categoryName,
      'title': submission.title,
      'description': submission.story,
      'target_amount': submission.targetAmount.toString(),
      'start_date': _toIsoDate(submission.startDate),
      'end_date': _toIsoDate(submission.endDate),
      'location': submission.location,
      'beneficiary_name': submission.patientName,
      'is_medical': '1',
      'patient_name': submission.patientName,
      'patient_type': submission.patientType,
      'hospital_name': submission.hospitalName,
      'diagnosis': submission.shortDiagnosis,
      'bank_name': submission.bankMethod,
      'account_number': submission.accountNumber,
      'account_holder_name': submission.accountHolderName,
      'expense_plans': jsonEncode(
        submission.expensePlans
            .map((e) => {'title': e.title, 'amount': e.amount})
            .toList(),
      ),
    };

    final files = <http.MultipartFile>[];
    if (thumbnailFilePath != null && thumbnailFilePath.isNotEmpty) {
      files.add(await http.MultipartFile.fromPath('thumbnail', thumbnailFilePath));
    }
    for (final path in documentFilePaths) {
      if (path.isNotEmpty) {
        files.add(await http.MultipartFile.fromPath('documents[]', path));
      }
    }
    for (final path in patientPhotoPaths) {
      if (path.isNotEmpty && File(path).existsSync()) {
        files.add(await http.MultipartFile.fromPath('patient_photos[]', path));
      }
    }

    await _sendMultipart('/operator/campaigns', fields, files);
    return submission;
  }

  Future<OperatorIncomesResult> fetchIncomes({
    String? campaignTitle,
    String? paymentMethod,
    bool? isSuccess,
    int page = 1,
    int perPage = 10,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (campaignTitle != null && campaignTitle.isNotEmpty) {
      query['campaign_title'] = campaignTitle;
    }
    if (paymentMethod != null && paymentMethod.isNotEmpty) {
      query['payment_method'] = paymentMethod;
    }
    if (isSuccess != null) {
      query['status'] = isSuccess ? 'success' : 'failed';
    }

    final json = await _client.getJson('/operator/incomes', queryParameters: query);
    final summary = (json['summary'] as Map<String, dynamic>?) ?? {};
    final filters = (json['filters'] as Map<String, dynamic>?) ?? {};
    final pagination = (json['pagination'] as Map<String, dynamic>?) ?? {};
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    final campaignsRaw = (filters['campaigns'] as List<dynamic>?) ?? [];
    final methodsRaw = (filters['payment_methods'] as List<dynamic>?) ?? [];

    return OperatorIncomesResult(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(FundIncomeItem.fromJson)
          .toList(),
      successCount: (summary['success_count'] as num?)?.toInt() ?? 0,
      failedCount: (summary['failed_count'] as num?)?.toInt() ?? 0,
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      campaignOptions: campaignsRaw
          .whereType<Map<String, dynamic>>()
          .map((e) => (e['title'] as String?) ?? '')
          .where((e) => e.isNotEmpty)
          .toList(),
      paymentMethodOptions: methodsRaw
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  Future<DisbursementRequest> submitPayout({
    required int campaignId,
    required double amount,
    required String bankName,
    required String accountNumber,
    required String ownerName,
    required String purpose,
    required String updateNews,
    List<String> documentFilePaths = const [],
  }) async {
    final fields = <String, String>{
      'campaign_id': campaignId.toString(),
      'amount': amount.toStringAsFixed(0),
      'bank_name': bankName,
      'account_number': accountNumber,
      'owner_name': ownerName,
      'purpose': purpose,
      'update_news': updateNews,
    };

    final files = <http.MultipartFile>[];
    for (final path in documentFilePaths) {
      if (path.isNotEmpty) {
        files.add(await http.MultipartFile.fromPath('documents[]', path));
      }
    }

    final json = await _sendMultipart('/operator/payouts', fields, files);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return DisbursementRequest.fromJson(data);
  }

  Future<DisbursementRequest> fetchPayoutDetail(int payoutId) async {
    final json = await _client.getJson('/operator/payouts/$payoutId');
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return DisbursementRequest.fromJson(data);
  }

  Future<List<ExpenseRecordItem>> fetchExpenses() async {
    final json = await _client.getJson('/operator/expenses');
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ExpenseRecordItem.fromJson)
        .toList();
  }

  Future<OperatorNotificationsResult> fetchNotifications() async {
    final json = await _client.getJson('/operator/notifications');
    final rawList = (json['data'] as List<dynamic>?) ?? [];
    return OperatorNotificationsResult(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(OperatorNotificationModel.fromJson)
          .toList(),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<int> markNotificationAsRead(int notificationId) async {
    final json = await _client.patchJson('/operator/notifications/$notificationId/read');
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<int> markAllNotificationsAsRead() async {
    final json = await _client.patchJson('/operator/notifications/read-all');
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> _sendMultipart(
    String path,
    Map<String, String> fields,
    List<http.MultipartFile> files,
  ) async {
    final token = _session.token;
    if (token == null || token.isEmpty) {
      await _session.handleUnauthorized();
      throw const ApiUnauthorizedException();
    }

    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConfig.baseUrl}$normalizedPath');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Accept'] = 'application/json';
    request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    request.files.addAll(files);

    try {
      final streamed = await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      final Map<String, dynamic> decoded = response.body.isNotEmpty
          ? (jsonDecode(response.body) as Map<String, dynamic>)
          : {};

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
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server BENEVO (${ApiConfig.baseUrl}).',
      );
    }
  }

  String _toIsoDate(String raw) {
    final trimmed = raw.trim();
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) {
      return trimmed;
    }
    final slashParts = trimmed.split('/');
    if (slashParts.length == 3) {
      final d = slashParts[0].padLeft(2, '0');
      final m = slashParts[1].padLeft(2, '0');
      final y = slashParts[2];
      return '$y-$m-$d';
    }
    const months = {
      'januari': '01',
      'februari': '02',
      'maret': '03',
      'april': '04',
      'mei': '05',
      'juni': '06',
      'juli': '07',
      'agustus': '08',
      'september': '09',
      'oktober': '10',
      'november': '11',
      'desember': '12',
    };
    final spaceParts = trimmed.split(RegExp(r'\s+'));
    if (spaceParts.length == 3) {
      final d = spaceParts[0].padLeft(2, '0');
      final m = months[spaceParts[1].toLowerCase()] ?? '01';
      final y = spaceParts[2];
      return '$y-$m-$d';
    }
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  String _formatNowIndo() {
    final now = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}, '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}
