import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:benevo_mobile/core/services/donation_service.dart';

void main() {
  tearDown(() {
    DonationService.instance.resetClient();
  });

  test('createDonation and confirmDonation call /api/donations endpoints', () async {
    bool confirmCalled = false;

    DonationService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/donations')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['campaign_id'], 7);
          expect(body['amount'], 100000);
          expect(body['payment_method'], 'QRIS');
          return http.Response(
            jsonEncode({
              'message': 'Transaksi donasi berhasil dibuat.',
              'data': {
                'donation_id': 55,
                'payment_id': 88,
                'campaign_id': 7,
                'amount': 100000,
                'celengan_used': 25000,
                'payable_amount': 75000,
                'payment_method': 'QRIS',
                'status': 'pending',
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/api/donations/55/confirm')) {
          confirmCalled = true;
          return http.Response(
            jsonEncode({
              'message': 'Pembayaran donasi berhasil dikonfirmasi.',
              'data': {'donation_id': 55, 'status': 'paid'},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      }),
    );

    final res = await DonationService.instance.createDonation(
      campaignId: 7,
      amount: 100000,
      paymentMethod: 'QRIS',
      useCelengan: true,
    );
    expect(res.donationId, 55);
    expect(res.celenganUsed, 25000);
    expect(res.payableAmount, 75000);

    await DonationService.instance.confirmDonation(res.donationId);
    expect(confirmCalled, isTrue);
  });

  test('createDonation parses nested DonationController notification payload', () async {
    DonationService.instance.setClient(
      MockClient((request) async {
        if (request.url.path.endsWith('/api/donations')) {
          return http.Response(
            jsonEncode({
              'message': 'Transaksi donasi berhasil dibuat dan menunggu pembayaran.',
              'data': {
                'donation': {
                  'donation_id': 77,
                  'campaign_id': 3,
                  'amount': '75000.00',
                  'status': 'pending',
                },
                'payment': {
                  'payment_id': 91,
                  'payment_method': 'QRIS',
                  'amount': '75000.00',
                  'status': 'pending',
                },
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      }),
    );

    final res = await DonationService.instance.createDonation(
      campaignId: 3,
      amount: 75000,
      paymentMethod: 'QRIS',
    );
    expect(res.donationId, 77);
    expect(res.paymentId, 91);
    expect(res.campaignId, 3);
    expect(res.amount, 75000);
    expect(res.payableAmount, 75000);
    expect(res.paymentMethod, 'QRIS');
    expect(res.status, 'pending');
  });
}
