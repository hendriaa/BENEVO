import 'package:benevo_mobile/features/inbox/models/notification_item_model.dart';
import 'package:benevo_mobile/features/inbox/screens/inbox_screen.dart';
import 'package:benevo_mobile/features/inbox/services/notification_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNotificationApiService extends NotificationApiService {
  final List<int> markedReadIds = [];
  bool markAllCalled = false;

  final List<NotificationItemModel> _records = [
    NotificationItemModel.fromJson({
      'notification_id': 101,
      'user_id': 3,
      'category': 'riwayat',
      'notification_type': 'donation_history',
      'tanggal': '2026-09-27T14:32:00+07:00',
      'tanggal_formatted': 'Minggu, 27 September 2026, 14:32 WIB',
      'tanggal_ringkas': 'Minggu, 27 September 2026',
      'judul': 'Bantuan Gempa DB Asli',
      'deskripsi': 'Donasi berhasil dicatat dari database.',
      'ringkasan': 'Donasi berhasil dicatat dari database.',
      'detail_story': 'Donasi berhasil dicatat dari database.',
      'nominal': 50000,
      'nominal_formatted': 'Rp 50.000',
      'metode_pembayaran': 'QRIS',
      'status': 'success',
      'status_label': 'Lunas',
      'is_read': false,
      'read_at': null,
      'campaign': {
        'title': 'Bantuan Gempa DB Asli',
        'category_name': 'Bencana Alam',
        'cover_image_url': 'assets/images/campaigns/s2_ntt.png',
        'collected_amount': 1500000,
      },
      'donation': {
        'transaction_code': '#BNV-20260927-101',
        'donor_name': 'Asya Putri',
      },
    }),
    NotificationItemModel.fromJson({
      'notification_id': 102,
      'user_id': 3,
      'category': 'kabar',
      'notification_type': 'campaign_disbursement',
      'tanggal': '2026-09-30T15:00:00+07:00',
      'tanggal_formatted': 'Rabu, 30 September 2026, 15:00 WIB',
      'tanggal_ringkas': 'Rabu, 30 September 2026',
      'judul': 'Pencairan Dana Operasi',
      'deskripsi': '30 September 2026 • Sebesar: Rp 143.000.000\n\nDana dicairkan ke rumah sakit.',
      'ringkasan': '30 September 2026 • Sebesar: Rp 143.000.000',
      'detail_story': 'Dana dicairkan ke rumah sakit.',
      'nominal': 143000000,
      'nominal_formatted': 'Rp 143.000.000',
      'status': 'pencairan_dana',
      'status_label': 'Pencairan Dana',
      'is_read': false,
      'read_at': null,
      'campaign': {
        'title': 'Operasi Pejuang Kanker DB',
        'category_name': 'Medis & Kesehatan',
        'cover_image_url': 'assets/images/campaigns/c1_kanker.png',
        'collected_amount': 200000000,
      },
    }),
    NotificationItemModel.fromJson({
      'notification_id': 103,
      'user_id': 3,
      'category': 'status',
      'notification_type': 'payment_pending',
      'tanggal': '2026-10-25T13:10:00+07:00',
      'tanggal_formatted': 'Minggu, 25 Oktober 2026, 13:10 WIB',
      'tanggal_ringkas': 'Minggu, 25 Oktober 2026',
      'judul': 'Menunggu Pembayaran',
      'deskripsi': 'Selesaikan pembayaran Anda.',
      'ringkasan': 'Selesaikan pembayaran Anda.',
      'detail_story': 'Selesaikan pembayaran Anda.',
      'nominal': 100000,
      'nominal_formatted': 'Rp 100.000',
      'metode_pembayaran': 'Mandiri Transfer',
      'status': 'pending',
      'status_label': 'Menunggu Pembayaran',
      'is_read': true,
      'read_at': '2026-10-25T13:15:00+07:00',
      'campaign': {
        'title': 'Patungan Untuk Hutan DB',
        'category_name': 'Lingkungan',
        'cover_image_url': 'assets/images/campaigns/s2_karhutla.png',
        'collected_amount': 5000000,
      },
      'donation': {
        'transaction_code': '#BNV-20261025-103',
        'donor_name': 'Asya Putri',
      },
    }),
  ];

  @override
  Future<NotificationPageResult> fetchNotifications({
    String category = 'semua',
    int page = 1,
    int perPage = 15,
  }) async {
    final filtered = category == 'semua'
        ? _records
        : _records.where((item) => item.category == category).toList();
    final unread = _records.where((e) => !e.isRead).length;
    return NotificationPageResult(
      items: filtered,
      unreadCount: unread,
      unreadByCategory: {
        'semua': unread,
        'riwayat': 1,
        'kabar': 1,
        'status': 0,
      },
      currentPage: 1,
      lastPage: 1,
      total: filtered.length,
      hasMorePages: false,
    );
  }

  @override
  Future<NotificationItemModel> markAsRead(int notificationId) async {
    markedReadIds.add(notificationId);
    final idx = _records.indexWhere((e) => e.notificationId == notificationId);
    if (idx != -1) {
      _records[idx] = _records[idx].copyWith(isRead: true);
      return _records[idx];
    }
    return _records.first;
  }

  @override
  Future<int> markAllAsRead({String category = 'semua'}) async {
    markAllCalled = true;
    for (int i = 0; i < _records.length; i++) {
      _records[i] = _records[i].copyWith(isRead: true);
    }
    return 0;
  }
}

void main() {
  testWidgets('InboxScreen loads live API data across tabs and marks read', (WidgetTester tester) async {
    final fakeApi = FakeNotificationApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: InboxScreen(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // Unread badge shows 2
    expect(find.text('2'), findsOneWidget);
    // Semua tab shows items from API
    expect(find.text('Bantuan Gempa DB Asli'), findsOneWidget);
    expect(find.text('Operasi Pejuang Kanker DB'), findsOneWidget);
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);

    // Switch to Kabar tab and tap Lihat Selengkapnya -> marks 102 as read
    await tester.tap(find.text('Kabar'));
    await tester.pumpAndSettle();
    expect(find.text('Operasi Pejuang Kanker DB'), findsOneWidget);

    await tester.tap(find.text('Lihat Selengkapnya'));
    await tester.pumpAndSettle();
    expect(fakeApi.markedReadIds, contains(102));
    expect(find.text('Dana dicairkan ke rumah sakit.'), findsOneWidget);
  });
}
