import 'package:flutter/material.dart';
import '../data/operator_dummy_data.dart';
import '../pages/manajemen_kampanye_page.dart';
import '../pages/pencairan_dana_page.dart';

/// Model item notifikasi dummy untuk Mobile Operator BENEVO.
class OperatorNotificationItem {
  final String title;
  final String message;
  final String timeAgo;
  final IconData icon;
  final Color badgeColor;
  bool isRead;

  OperatorNotificationItem({
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.icon,
    required this.badgeColor,
    this.isRead = false,
  });
}

/// Daftar notifikasi dummy awal sesuai screenshot.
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
}) {
  final items = notifications ?? createDummyOperatorNotifications();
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
              child: _NotifikasiPopoverCard(items: items),
            ),
          ),
        ],
      );
    },
  );
}

class _NotifikasiPopoverCard extends StatefulWidget {
  final List<OperatorNotificationItem> items;

  const _NotifikasiPopoverCard({required this.items});

  @override
  State<_NotifikasiPopoverCard> createState() => _NotifikasiPopoverCardState();
}

class _NotifikasiPopoverCardState extends State<_NotifikasiPopoverCard> {
  static const Color _purpleDark = Color(0xFF432178);
  static const Color _unreadBg = Color(0xFFD9D0E8);

  int get _unreadCount => widget.items.where((e) => !e.isRead).length;

  void _markAllRead() {
    setState(() {
      for (final item in widget.items) {
        item.isRead = true;
      }
    });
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
                  ...List.generate(widget.items.length, (index) {
                    final item = widget.items[index];
                    return InkWell(
                      key: ValueKey('notification_item_$index'),
                      onTap: () {
                        setState(() {
                          item.isRead = true;
                        });
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        final isPencairan =
                            item.title.toLowerCase().contains('pencairan');
                        navigator.push(
                          MaterialPageRoute(
                            builder: (_) => isPencairan
                                ? PencairanDanaPage(
                                    campaign:
                                        OperatorDummyData.managedCampaigns.first,
                                  )
                                : const ManajemenKampanyePage(),
                          ),
                        );
                      },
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
                                          margin:
                                              const EdgeInsets.only(left: 4),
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
