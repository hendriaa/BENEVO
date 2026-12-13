import 'dart:io' show Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../data/operator_dummy_data.dart';
import '../pages/catatan_pengeluaran_page.dart';
import '../pages/detail_kampanye_page.dart';
import '../pages/manajemen_kampanye_page.dart';
import '../pages/pencairan_dana_page.dart';
import '../pages/status_pencairan_dana_page.dart';
import '../services/operator_api_service.dart';

/// Model item notifikasi untuk Mobile Operator BENEVO.
class OperatorNotificationItem {
  final int? notificationId;
  final String title;
  final String message;
  final String timeAgo;
  final IconData icon;
  final Color badgeColor;
  final int? relatedCampaignId;
  final int? relatedPayoutId;
  final String targetType;
  bool isRead;

  OperatorNotificationItem({
    this.notificationId,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.icon,
    required this.badgeColor,
    this.relatedCampaignId,
    this.relatedPayoutId,
    this.targetType = 'general',
    this.isRead = false,
  });

  factory OperatorNotificationItem.fromModel(OperatorNotificationModel model) {
    final type = model.notificationType.toLowerCase();
    IconData icon = Icons.notifications_rounded;
    Color badge = const Color(0xFF63B3FF);

    if (type.contains('frozen')) {
      icon = Icons.pan_tool_rounded;
      badge = const Color(0xFF63B3FF);
    } else if (type.contains('reported')) {
      icon = Icons.flag_rounded;
      badge = const Color(0xFFFFA756);
    } else if (type.contains('approved') || type.contains('success')) {
      icon = Icons.check_circle_outline_rounded;
      badge = const Color(0xFF62E37E);
    } else if (type.contains('rejected') || type.contains('failed')) {
      icon = Icons.block_rounded;
      badge = const Color(0xFFFF3B30);
    } else if (type.contains('payout') || type.contains('pending')) {
      icon = Icons.account_balance_wallet_rounded;
      badge = const Color(0xFFFFA756);
    }

    return OperatorNotificationItem(
      notificationId: model.notificationId,
      title: model.title,
      message: model.message,
      timeAgo: model.timeAgo,
      icon: icon,
      badgeColor: badge,
      relatedCampaignId: model.relatedCampaignId,
      relatedPayoutId: model.relatedPayoutId,
      targetType: model.targetType,
      isRead: model.isRead,
    );
  }
}

/// Daftar notifikasi dummy awal untuk mode widget test tanpa backend.
List<OperatorNotificationItem> createDummyOperatorNotifications() => [
      OperatorNotificationItem(
        title: 'Kampanye dibekukan',
        message: '"Bantu Korban Banjir Fontaine" dibekukan admin',
        timeAgo: '5 menit lalu',
        icon: Icons.pan_tool_rounded,
        badgeColor: const Color(0xFF63B3FF),
        isRead: false,
      ),
      OperatorNotificationItem(
        title: 'Kampanye dilaporkan',
        message:
            '"Sumbangan Panti Asuhan" dilaporkan donatur dan akan di tindak lanjuti oleh admin',
        timeAgo: '2 jam lalu',
        icon: Icons.flag_rounded,
        badgeColor: const Color(0xFFFFA756),
        isRead: false,
      ),
      OperatorNotificationItem(
        title: 'Pencairan Kampanye disetujui',
        message:
            'Pengajuan pada kampanye "Bantu Banjir Bandang Aceh" sebesar Rp 5.000.000 disetujui oleh admin',
        timeAgo: '1 hari lalu',
        icon: Icons.check_circle_outline_rounded,
        badgeColor: const Color(0xFF62E37E),
        isRead: false,
      ),
      OperatorNotificationItem(
        title: 'Pencairan Kampanye disetujui',
        message:
            'Pengajuan pencairan pada kampanye sebesar Rp 5.000.000 ditolak',
        timeAgo: '2 hari lalu',
        icon: Icons.block_rounded,
        badgeColor: const Color(0xFFFF3B30),
        isRead: true,
      ),
    ];

/// Menampilkan panel popover Notifikasi tepat di bawah ikon lonceng.
Future<void> showNotifikasiPopover(
  BuildContext context, {
  required BuildContext anchorContext,
  List<OperatorNotificationItem>? notifications,
  OperatorApiService? apiService,
  ValueChanged<int>? onUnreadCountChanged,
}) {
  final RenderBox? bellBox = anchorContext.findRenderObject() as RenderBox?;
  final RenderBox? overlayBox =
      Overlay.of(context).context.findRenderObject() as RenderBox?;

  double topOffset = kToolbarHeight + MediaQuery.of(context).padding.top + 4;
  double rightOffset = 16;

  if (bellBox != null && overlayBox != null) {
    final bellOffset = bellBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    topOffset = bellOffset.dy + bellBox.size.height + 2;
    rightOffset = (overlayBox.size.width - (bellOffset.dx + bellBox.size.width))
        .clamp(12.0, 80.0);
  }

  return showDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    builder: (dialogContext) {
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => Navigator.of(dialogContext).pop(),
            ),
          ),
          Positioned(
            top: topOffset,
            right: rightOffset,
            child: Material(
              color: Colors.transparent,
              child: _NotifikasiPopoverCard(
                initialItems: notifications,
                apiService: apiService,
                onUnreadCountChanged: onUnreadCountChanged,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _NotifikasiPopoverCard extends StatefulWidget {
  final List<OperatorNotificationItem>? initialItems;
  final OperatorApiService? apiService;
  final ValueChanged<int>? onUnreadCountChanged;

  const _NotifikasiPopoverCard({
    this.initialItems,
    this.apiService,
    this.onUnreadCountChanged,
  });

  @override
  State<_NotifikasiPopoverCard> createState() => _NotifikasiPopoverCardState();
}

class _NotifikasiPopoverCardState extends State<_NotifikasiPopoverCard> {
  static const Color _purpleDark = Color(0xFF432178);
  static const Color _unreadBg = Color(0xFFD9D0E8);

  late final OperatorApiService _apiService;
  late List<OperatorNotificationItem> _items;
  bool _isLoading = false;
  int? _serverUnreadCount;

  bool get _useLiveApi {
    if (widget.initialItems != null) return false;
    if (widget.apiService != null) return true;
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? OperatorApiService.instance;
    if (_useLiveApi) {
      _items = [];
      _loadNotifications();
    } else {
      _items = widget.initialItems ?? createDummyOperatorNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _items = result.items.map(OperatorNotificationItem.fromModel).toList();
        _serverUnreadCount = result.unreadCount;
        _isLoading = false;
      });
      widget.onUnreadCountChanged?.call(result.unreadCount);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  int get _unreadCount =>
      _serverUnreadCount ?? _items.where((e) => !e.isRead).length;

  Future<void> _markAllRead() async {
    setState(() {
      for (final item in _items) {
        item.isRead = true;
      }
      _serverUnreadCount = 0;
    });
    widget.onUnreadCountChanged?.call(0);

    if (_useLiveApi) {
      try {
        final unread = await _apiService.markAllNotificationsAsRead();
        if (!mounted) return;
        setState(() => _serverUnreadCount = unread);
        widget.onUnreadCountChanged?.call(unread);
      } catch (_) {
        // Pertahankan UI responsif
      }
    }
  }

  Future<void> _onNotificationTap(OperatorNotificationItem item) async {
    if (!item.isRead) {
      setState(() {
        item.isRead = true;
        if (_serverUnreadCount != null && _serverUnreadCount! > 0) {
          _serverUnreadCount = _serverUnreadCount! - 1;
        }
      });
      widget.onUnreadCountChanged?.call(_unreadCount);

      if (_useLiveApi && item.notificationId != null) {
        try {
          final unread =
              await _apiService.markNotificationAsRead(item.notificationId!);
          widget.onUnreadCountChanged?.call(unread);
        } catch (_) {}
      }
    }

    if (!mounted) return;
    final navigator = Navigator.of(context);
    navigator.pop();

    if (!_useLiveApi) {
      final isPencairan = item.title.toLowerCase().contains('pencairan');
      navigator.push(
        MaterialPageRoute(
          builder: (_) => isPencairan
              ? PencairanDanaPage(
                  campaign: OperatorDummyData.managedCampaigns.first,
                )
              : const ManajemenKampanyePage(),
        ),
      );
      return;
    }

    if (item.targetType == 'payout' && item.relatedPayoutId != null) {
      try {
        final payout = await _apiService.fetchPayoutDetail(item.relatedPayoutId!);
        navigator.push(
          MaterialPageRoute(
            builder: (_) => StatusPencairanDanaPage(request: payout),
          ),
        );
        return;
      } catch (_) {
        navigator.push(
          MaterialPageRoute(builder: (_) => const CatatanPengeluaranPage()),
        );
        return;
      }
    }

    if (item.relatedCampaignId != null) {
      try {
        final campaign =
            await _apiService.fetchCampaignDetail(item.relatedCampaignId!);
        navigator.push(
          MaterialPageRoute(
            builder: (_) => DetailKampanyePage(campaign: campaign),
          ),
        );
        return;
      } catch (_) {}
    }

    navigator.push(
      MaterialPageRoute(builder: (_) => const ManajemenKampanyePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 268,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CustomPaint(
              size: const Size(14, 7),
              painter: _UpwardTrianglePainter(),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2DCEB), width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Notifikasi',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF4B445B),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDD6EC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_unreadCount baru',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF583393),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFEAE5F3)),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _purpleDark,
                          ),
                        ),
                      ),
                    )
                  else if (_items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                      child: Text(
                        'Belum ada notifikasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8C849C),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_items.length, (index) {
                            final item = _items[index];
                            return InkWell(
                              key: ValueKey('notification_item_$index'),
                              onTap: () => _onNotificationTap(item),
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                                decoration: BoxDecoration(
                                  color: item.isRead ? Colors.white : _unreadBg,
                                  border: const Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFEAE5F3),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: item.badgeColor,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        item.icon,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF1E192B),
                                                  ),
                                                ),
                                              ),
                                              if (!item.isRead)
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  margin: const EdgeInsets.only(left: 4),
                                                  decoration: const BoxDecoration(
                                                    color: _purpleDark,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.message,
                                            style: const TextStyle(
                                              fontSize: 8.5,
                                              height: 1.25,
                                              color: Color(0xFF4B445B),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            item.timeAgo,
                                            style: const TextStyle(
                                              fontSize: 7.5,
                                              color: Color(0xFF8C849C),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  InkWell(
                    key: const ValueKey('mark_all_read_button'),
                    onTap: _markAllRead,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Tandai sudah dibaca',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: _purpleDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpwardTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
