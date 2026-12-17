import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';
import 'auth_service.dart';
import 'auth_session.dart';

class DonationApiException implements Exception {
  final String message;
  final int? statusCode;

  const DonationApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class CelenganTransactionItem {
  final int id;
  final int? donationId;
  final String type;
  final int amount;
  final String? description;
  final String? createdAt;

  const CelenganTransactionItem({
    required this.id,
    this.donationId,
    required this.type,
    required this.amount,
    this.description,
    this.createdAt,
  });

  factory CelenganTransactionItem.fromJson(Map<String, dynamic> json) {
    return CelenganTransactionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      donationId: (json['donation_id'] as num?)?.toInt(),
      type: (json['type'] as String?) ?? 'credit',
      amount: (double.tryParse(json['amount']?.toString() ?? '') ?? 0).round(),
      description: json['description'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class CelenganSummary {
  final int balance;
  final List<CelenganTransactionItem> transactions;

  const CelenganSummary({
    required this.balance,
    required this.transactions,
  });

  factory CelenganSummary.fromJson(Map<String, dynamic> json) {
    final rawTx = json['transactions'] as List<dynamic>? ?? const [];
    return CelenganSummary(
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      transactions: rawTx
          .whereType<Map<String, dynamic>>()
          .map(CelenganTransactionItem.fromJson)
          .toList(),
    );
  }
}

class DonationResult {
  final int donationId;
  final int paymentId;
  final int campaignId;
  final int amount;
  final int celenganUsed;
  final int payableAmount;
  final String paymentMethod;
  final String status;

  const DonationResult({
    required this.donationId,
    required this.paymentId,
    required this.campaignId,
    required this.amount,
    required this.celenganUsed,
    required this.payableAmount,
    required this.paymentMethod,
    required this.status,
  });

  factory DonationResult.fromJson(Map<String, dynamic> json) {
    final donationMap = json['donation'] is Map<String, dynamic>
        ? json['donation'] as Map<String, dynamic>
        : null;
    final paymentMap = json['payment'] is Map<String, dynamic>
        ? json['payment'] as Map<String, dynamic>
        : null;

    int parseInt(dynamic value) {
      if (value is num) return value.toInt();
      if (value is String) return (double.tryParse(value) ?? 0).round();
      return 0;
    }

    final parsedAmount = parseInt(json['amount'] ?? donationMap?['amount']);
    final parsedPayable = json.containsKey('payable_amount')
        ? parseInt(json['payable_amount'])
        : parseInt(paymentMap?['amount'] ?? parsedAmount);

    return DonationResult(
      donationId: parseInt(json['donation_id'] ?? donationMap?['donation_id']),
      paymentId: parseInt(json['payment_id'] ?? paymentMap?['payment_id']),
      campaignId: parseInt(json['campaign_id'] ?? donationMap?['campaign_id']),
      amount: parsedAmount,
      celenganUsed: parseInt(json['celengan_used']),
      payableAmount: parsedPayable,
      paymentMethod: (json['payment_method'] as String?) ??
          (paymentMap?['payment_method'] as String?) ??
          '',
      status: (json['status'] as String?) ??
          (donationMap?['status'] as String?) ??
          'pending',
    );
  }
}

class DonationService {
  DonationService._();

  static final DonationService instance = DonationService._();

  http.Client _client = http.Client();

  void setClient(http.Client client) {
    _client = client;
  }

  void resetClient() {
    _client = http.Client();
  }

  Future<DonationResult> createDonation({
    required int campaignId,
    required int amount,
    required String paymentMethod,
    String? donorName,
    String? donorEmail,
    String? donorMessage,
    bool isAnonymous = false,
    bool useCelengan = false,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/donations');
    final token = AuthService.instance.token ?? AuthSession.instance.token;

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await _client
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'campaign_id': campaignId,
            'amount': amount,
            'payment_method': paymentMethod,
            'donor_name': donorName,
            'donor_email': donorEmail,
            'donor_message': donorMessage,
            'is_anonymous': isAnonymous,
            'use_celengan': useCelengan,
          }),
        )
        .timeout(const Duration(seconds: 15));

    Map<String, dynamic> decoded = {};
    try {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      }
    } catch (_) {}

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = decoded['data'];
      if (data is Map<String, dynamic>) {
        return DonationResult.fromJson(data);
      }
    }

    final msg = decoded['message'] is String
        ? decoded['message'] as String
        : 'Gagal membuat transaksi donasi (${response.statusCode})';
    throw DonationApiException(msg, statusCode: response.statusCode);
  }

  Future<void> confirmDonation(int donationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/donations/$donationId/confirm');
    final response = await _client
        .post(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw DonationApiException(
        'Gagal mengonfirmasi pembayaran (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
  }

  Future<CelenganSummary> getCelengan() async {
    final token = AuthService.instance.token ?? AuthSession.instance.token;
    if (token == null || token.isEmpty) {
      throw const DonationApiException('Sesi login tidak ditemukan.', statusCode: 401);
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/celengan');
    final response = await _client
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 12));

    Map<String, dynamic> decoded = {};
    try {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      }
    } catch (_) {}

    if (response.statusCode == 200 && decoded['data'] is Map<String, dynamic>) {
      return CelenganSummary.fromJson(decoded['data'] as Map<String, dynamic>);
    }

    final msg = decoded['message'] is String
        ? decoded['message'] as String
        : 'Gagal memuat saldo Celengan (${response.statusCode})';
    throw DonationApiException(msg, statusCode: response.statusCode);
  }
}
