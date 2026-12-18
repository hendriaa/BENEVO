import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? customIcon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const CategoryItem({
    super.key,
    required this.title,
    this.icon,
    this.customIcon,
    this.iconColor = const Color(0xFF5B33A7),
    this.backgroundColor = Colors.white,
    this.onTap,
  });

  static const Map<String, String> _categoryAssetMap = {
    'Bencana Alam': 'assets/images/categories/bencana_alam.png',
    'Balita & Anak Sakit': 'assets/images/categories/balita_anak_sakit.png',
    'Bantuan & Medis': 'assets/images/categories/bantuan_medis.png',
    'Bantuan Pendidikan': 'assets/images/categories/bantuan_pendidikan.png',
    'Lingkungan': 'assets/images/categories/lingkungan.png',
    'Kegiatan Sosial': 'assets/images/categories/kegiatan_sosial.png',
    'Infrastruktur Umum': 'assets/images/categories/infrastruktur_umum.png',
    'Karya Kreatif & Usaha': 'assets/images/categories/karya_kreatif.png',
    'Karya Kreatif & Modal Usaha':
        'assets/images/categories/karya_kreatif.png',
    'Panti Asuhan': 'assets/images/categories/panti_asuhan.png',
    'Tempat Ibadah': 'assets/images/categories/tempat_ibadah.png',
    'Menolong Hewan': 'assets/images/categories/menolong_hewan.png',
    'Difabel': 'assets/images/categories/difabel.png',
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFEADBFA).withValues(alpha: 0.7),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5B33A7).withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Center(
                    child: customIcon ??
                        buildIllustratedCategoryIcon(title, fallbackIcon: icon),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C2438),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildIllustratedCategoryIcon(
    String title, {
    IconData? fallbackIcon,
  }) {
    final assetPath = _categoryAssetMap[title];
    if (assetPath != null) {
      return Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => Icon(
          fallbackIcon ?? Icons.category_rounded,
          color: const Color(0xFF5B33A7),
          size: 24,
        ),
      );
    }

    return Icon(
      fallbackIcon ?? Icons.category_rounded,
      color: const Color(0xFF5B33A7),
      size: 24,
    );
  }
}
