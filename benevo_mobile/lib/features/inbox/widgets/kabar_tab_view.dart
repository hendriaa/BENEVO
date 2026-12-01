import 'package:flutter/material.dart';
import 'refund_notification_row.dart';

class KabarUpdateItem {
  final String type;
  final String title;
  final String info;
  final String detailStory;

  const KabarUpdateItem({
    required this.type,
    required this.title,
    required this.info,
    required this.detailStory,
  });
}

class KabarTabView extends StatelessWidget {
  const KabarTabView({super.key});

  static const List<KabarUpdateItem> items = [
    KabarUpdateItem(
      type: 'Pencairan Dana',
      title: 'Genggaman Tangan, untuk Operasi Pejuang Kanker',
      info: '30 September 2026 • Sebesar: Rp143.000.000',
      detailStory:
          'Dana sebesar Rp143.000.000 telah berhasil dicairkan ke rekening rumah sakit rekanan untuk membiayai operasi lanjutan pasien pejuang kanker stadium 3.',
    ),
    KabarUpdateItem(
      type: 'Kabar terbaru',
      title: 'Bantuan Medis Korban Gempa NTT',
      info: '25 September 2026 • 68 Anak-Anak 70 Orang Dewasa Luka Luka',
      detailStory:
          'Tim relawan medis telah tiba di posko bencana NTT untuk memberikan penanganan pertama pada 68 anak-anak dan 70 orang dewasa korban luka-luka.',
    ),
    KabarUpdateItem(
      type: 'Kabar terbaru',
      title: 'Bantuan Medis Korban Gempa NTT',
      info: '25 September 2026 • Pengobatan Telah di salurkan dari pihak pe...',
      detailStory:
          'Pengobatan dan suplemen darurat telah disalurkan dari pihak penyalur kepada posko terpencil yang sebelumnya sempat terisolasi.',
    ),
    KabarUpdateItem(
      type: 'Pencairan Dana',
      title: 'Bangun Jalan Aspal Kampung Durian Runtuh',
      info: '27 September 2026 • Sebesar: Rp64.000.000',
      detailStory:
          'Pencairan termin pertama sebesar Rp64.000.000 telah diterima oleh pengurus desa untuk pengadaan aspal dan semen pengerasan jalan utama kampung.',
    ),
    KabarUpdateItem(
      type: 'Pencairan Dana',
      title: 'Patungan Untuk Hutan',
      info: '18 September 2026 • Sebesar: Rp13.500.000',
      detailStory:
          'Sebesar Rp13.500.000 dana tahap 2 telah disalurkan untuk pembelian 250 bibit pohon endemik dan alat pemantau kebakaran hutan.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final totalCount = items.length + 1;

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: totalCount,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFE8E4F0),
      ),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const RefundNotificationRow();
        }
        return KabarItemRow(item: items[index - 1]);
      },
    );
  }
}

class KabarItemRow extends StatelessWidget {
  final KabarUpdateItem item;

  const KabarItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final separatorIndex = item.info.indexOf('•');
    final hasAmountHighlight = item.info.contains('Sebesar:');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.type,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F1A28),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF26183F),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          if (hasAmountHighlight && separatorIndex != -1)
            RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: const TextStyle(fontSize: 11),
                children: [
                  TextSpan(
                    text: item.info.substring(0, separatorIndex + 1),
                    style: const TextStyle(color: Color(0xFF867E96)),
                  ),
                  TextSpan(
                    text: item.info.substring(separatorIndex + 1),
                    style: const TextStyle(
                      color: Color(0xFF53388A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              item.info,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF867E96),
                fontWeight: FontWeight.w400,
              ),
            ),
          const SizedBox(height: 9),
          SizedBox(
            height: 28,
            child: ElevatedButton(
              onPressed: () => _showUpdateDetailModal(context, item),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF53388A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: const Text(
                'Lihat Selengkapnya',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _showUpdateDetailModal(
      BuildContext context, KabarUpdateItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2DCED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF22C55E),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.type,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF26183F),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.info,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF757185),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFEFEAF5)),
              const SizedBox(height: 16),
              Text(
                item.detailStory,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Color(0xFF4A4458),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF53388A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
