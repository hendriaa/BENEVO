import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_config.dart';
import 'auth_service.dart';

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
    return DonationResult(
      donationId: (json['donation_id'] as num?)?.toInt() ?? 0,
      paymentId: (json['payment_id'] as num?)?.toInt() ?? 0,
      campaignId: (json['campaign_id'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      celenganUsed: (json['celengan_used'] as num?)?.toInt() ?? 0,
      payableAmount: (json['payable_amount'] as num?)?.toInt() ?? 0,
      paymentMethod: (json['payment_method'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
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
    final token = AuthService.instance.token;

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

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = (decoded is Map<String, dynamic> ? decoded['data'] : null);
      if (data is Map<String, dynamic>) {
        return DonationResult.fromJson(data);
      }
    }

    final msg = decoded is Map<String, dynamic> && decoded['message'] is String
        ? decoded['message'] as String
        : 'Gagal membuat transaksi donasi (${response.statusCode})';
    throw Exception(msg);
  }

  Future<void> confirmDonation(int donationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/donations/$donationId/confirm');
    final response = await _client
        .post(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengonfirmasi pembayaran (${response.statusCode})');
    }
  }
}
