import 'package:flutter/material.dart';

/// Jenis kategori galang dana untuk halaman Pilih Kategori Galang Dana.
enum KategoriGalangDanaType {
  bantuanPendidikan,
  bencanaAlam,
  difabel,
  infrastrukturUmum,
  karyaKreatifDanModalUsaha,
  kegiatanSosial,
  lingkungan,
  tempatIbadah,
  pantiAsuhan,
  menolongHewan,
}

/// Model data statis/dummy untuk setiap kategori galang dana.
class KategoriGalangDanaItem {
  final KategoriGalangDanaType type;
  final String name;
  final String? sheetTitle;
  final String description;

  const KategoriGalangDanaItem({
    required this.type,
    required this.name,
    this.sheetTitle,
    required this.description,
  });

  String get modalTitle => sheetTitle ?? name;
}

/// Daftar kategori galang dana dummy sesuai urutan pada desain UI/UX.
const List<KategoriGalangDanaItem> dummyKategoriGalangDanaList = [
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.bantuanPendidikan,
    name: 'Bantuan Pendidikan',
    description:
        'Galang dana bantuan untuk bidang pendidikan, seperti beasiswa, biaya operasional pendidikan, dan pembangunan sekolah.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.bencanaAlam,
    name: 'Bencana Alam',
    description: 'Galang dana untuk penanganan bencana alam di Indonesia.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.difabel,
    name: 'Difabel',
    description:
        'Galang dana untuk penyediaan alat bantu bagi difabel (cth. penyediaan kursi roda, sepatu terapi, dan alat bantu dengar).',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.infrastrukturUmum,
    name: 'Infrastruktur Umum',
    sheetTitle: 'Infrastruktur umum',
    description:
        'Galang dana untuk pembangunan infrastruktur (cth. rumah penduduk kurang layak, jembatan, gapura) dan utilitas publik, seperti pengadaan air dan listrik.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.karyaKreatifDanModalUsaha,
    name: 'Karya Kreatif dan Modal Usaha',
    description:
        'Galang dana yang berkaitan dengan kewirausahaan, kreativitas, inovasi produk, apresiasi karya dan pameran.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.kegiatanSosial,
    name: 'Kegiatan Sosial',
    description:
        'Galang dana bantuan kegiatan sosial kepada orang yang membutuhkan (cth. bantuan sosial untuk lansia, kegiatan sosial komunitas dan Gotong royong)',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.lingkungan,
    name: 'Lingkungan',
    description:
        'Galang dana untuk pelestarian alam dan lingkungan, seperti reforestasi dan manajemen sampah (bukan galang dana bantuan untuk hewan).',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.tempatIbadah,
    name: 'Tempat Ibadah',
    description:
        'Galang dana untuk pembangunan, kegiatan, dan bantuan dalam setiap keagamaan yang ada di Indonesia, ataupun di luar negara.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.pantiAsuhan,
    name: 'Panti Asuhan',
    description:
        'Galang dana bantuan untuk lembaga panti asuhan, seperti pengadaan logistik dan pembangunan rumah panti asuhan.',
  ),
  KategoriGalangDanaItem(
    type: KategoriGalangDanaType.menolongHewan,
    name: 'Menolong Hewan',
    description:
        'Galang dana untuk pengobatan hewan peliharaan, aksi keselamatan satwa, konservasi hewan langka, atau bantuan kebun binatang.',
  ),
];

/// Ikon ilustrasi vektor khusus untuk setiap kategori galang dana.
class KategoriGalangDanaIcon extends StatelessWidget {
  final KategoriGalangDanaType type;
  final double size;

  const KategoriGalangDanaIcon({
    super.key,
    required this.type,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _KategoriIconPainter(type: type),
      ),
    );
  }
}

class _KategoriIconPainter extends CustomPainter {
  final KategoriGalangDanaType type;

  _KategoriIconPainter({required this.type});

  static const Color _purpleDark = Color(0xFF5A3795);
  static const Color _purpleMid = Color(0xFF7B5FB2);
  static const Color _purpleLight = Color(0xFFC5B6E2);
  static const Color _yellow = Color(0xFFF6CB46);
  static const Color _yellowSoft = Color(0xFFFBE38E);
  static const Color _cream = Color(0xFFF7EBC3);

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case KategoriGalangDanaType.bantuanPendidikan:
        _paintEducation(canvas, size);
      case KategoriGalangDanaType.bencanaAlam:
        _paintDisaster(canvas, size);
      case KategoriGalangDanaType.difabel:
        _paintDisability(canvas, size);
      case KategoriGalangDanaType.infrastrukturUmum:
        _paintInfrastructure(canvas, size);
      case KategoriGalangDanaType.karyaKreatifDanModalUsaha:
        _paintCreative(canvas, size);
      case KategoriGalangDanaType.kegiatanSosial:
        _paintSocial(canvas, size);
      case KategoriGalangDanaType.lingkungan:
        _paintEnvironment(canvas, size);
      case KategoriGalangDanaType.tempatIbadah:
        _paintWorship(canvas, size);
      case KategoriGalangDanaType.pantiAsuhan:
        _paintOrphanage(canvas, size);
      case KategoriGalangDanaType.menolongHewan:
        _paintAnimal(canvas, size);
    }
  }

  void _paintEducation(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Book base at bottom
    final bookCover = Paint()
      ..color = _purpleLight
      ..style = PaintingStyle.fill;
    final bookSpine = Paint()
      ..color = _purpleMid
      ..style = PaintingStyle.fill;
    final pagesPaint = Paint()
      ..color = _cream
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.68, w * 0.72, h * 0.22),
        const Radius.circular(2.5),
      ),
      bookCover,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.68, w * 0.12, h * 0.22),
        const Radius.circular(2),
      ),
      bookSpine,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.26, h * 0.72, w * 0.56, h * 0.13),
      pagesPaint,
    );

    // Graduation cap above book
    final capBand = Paint()
      ..color = _purpleMid
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.36, w * 0.40, h * 0.20),
        const Radius.circular(3),
      ),
      capBand,
    );

    final capTop = Path()
      ..moveTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.88, h * 0.30)
      ..lineTo(w * 0.50, h * 0.46)
      ..lineTo(w * 0.12, h * 0.30)
      ..close();
    canvas.drawPath(capTop, Paint()..color = _purpleDark);

    // Tassel on right
    final tasselStroke = Paint()
      ..color = _purpleMid
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.78, h * 0.34),
      Offset(w * 0.78, h * 0.56),
      tasselStroke,
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.58),
      w * 0.045,
      Paint()..color = _yellow,
    );
  }

  void _paintDisaster(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Yellow sun/glow on left
    canvas.drawCircle(
      Offset(w * 0.26, h * 0.48),
      w * 0.16,
      Paint()..color = _yellowSoft,
    );
    canvas.drawCircle(
      Offset(w * 0.24, h * 0.50),
      w * 0.10,
      Paint()..color = _yellow,
    );

    // Back lighter mountain
    final backHill = Path()
      ..moveTo(w * 0.10, h * 0.78)
      ..lineTo(w * 0.38, h * 0.44)
      ..lineTo(w * 0.62, h * 0.78)
      ..close();
    canvas.drawPath(backHill, Paint()..color = _purpleLight);

    // Main purple mountain / landslide peak on right
    final mainPeak = Path()
      ..moveTo(w * 0.32, h * 0.78)
      ..lineTo(w * 0.62, h * 0.26)
      ..lineTo(w * 0.88, h * 0.78)
      ..close();
    canvas.drawPath(mainPeak, Paint()..color = _purpleDark);

    // Foreground wave / ground line
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.74, w * 0.84, h * 0.08),
        const Radius.circular(2),
      ),
      Paint()..color = _purpleMid,
    );
  }

  void _paintDisability(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Small yellow sparkle at top-left
    canvas.drawCircle(
      Offset(w * 0.22, h * 0.30),
      w * 0.045,
      Paint()..color = _yellowSoft,
    );

    // Wheelchair wheel arc (purple)
    final wheelPaint = Paint()
      ..color = _purpleDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(w * 0.44, h * 0.66),
        radius: w * 0.20,
      ),
      -0.3,
      4.5,
      false,
      wheelPaint,
    );

    // Person silhouette in lavender-purple
    final personFill = Paint()
      ..color = _purpleLight
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.42, h * 0.22), w * 0.09, personFill);

    final bodyPaint = Paint()
      ..color = _purpleLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final bodyPath = Path()
      ..moveTo(w * 0.42, h * 0.34)
      ..lineTo(w * 0.42, h * 0.56)
      ..lineTo(w * 0.68, h * 0.56)
      ..lineTo(w * 0.76, h * 0.78);
    canvas.drawPath(bodyPath, bodyPaint);
  }

  void _paintInfrastructure(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Golden-yellow road/river base at bottom
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.62, w * 0.88, h * 0.20),
        const Radius.circular(3),
      ),
      Paint()..color = _yellowSoft,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.62, w * 0.88, h * 0.07),
        const Radius.circular(2),
      ),
      Paint()..color = _yellow,
    );

    // Bridge arch and deck (purple)
    final bridgePaint = Paint()
      ..color = _purpleDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    // Top deck rail
    canvas.drawLine(
      Offset(w * 0.14, h * 0.36),
      Offset(w * 0.86, h * 0.36),
      bridgePaint,
    );
    // Arch beneath deck
    final archPath = Path()
      ..moveTo(w * 0.16, h * 0.60)
      ..quadraticBezierTo(w * 0.50, h * 0.22, w * 0.84, h * 0.60);
    canvas.drawPath(archPath, bridgePaint);

    // Vertical bridge cables/pillars
    final cablePaint = Paint()
      ..color = _purpleMid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final xFrac in [0.18, 0.34, 0.50, 0.66, 0.82]) {
      canvas.drawLine(
        Offset(w * xFrac, h * 0.36),
        Offset(w * xFrac, h * 0.60),
        cablePaint,
      );
    }
  }

  void _paintCreative(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sparkle rays around bulb
    final rayPaint = Paint()
      ..color = _purpleLight
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.50, h * 0.08), Offset(w * 0.50, h * 0.15), rayPaint);
    canvas.drawLine(Offset(w * 0.18, h * 0.24), Offset(w * 0.24, h * 0.28), rayPaint);
    canvas.drawLine(Offset(w * 0.82, h * 0.24), Offset(w * 0.76, h * 0.28), rayPaint);

    // Tiny accent dots
    canvas.drawCircle(Offset(w * 0.74, h * 0.34), 1.6, Paint()..color = _purpleDark);
    canvas.drawCircle(Offset(w * 0.24, h * 0.56), 1.5, Paint()..color = _purpleDark);

    // Bulb glow & glass
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.42),
      w * 0.22,
      Paint()..color = _yellowSoft,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.41),
      w * 0.17,
      Paint()..color = _yellow,
    );

    // Neck + purple screw base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.56, w * 0.22, h * 0.16),
        const Radius.circular(2),
      ),
      Paint()..color = _yellow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.71, w * 0.22, h * 0.14),
        const Radius.circular(3),
      ),
      Paint()..color = _purpleMid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.43, h * 0.84, w * 0.14, h * 0.06),
        const Radius.circular(2),
      ),
      Paint()..color = _purpleDark,
    );
  }

  void _paintSocial(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Items sticking out of the donation box
    canvas.drawCircle(
      Offset(w * 0.34, h * 0.36),
      w * 0.11,
      Paint()..color = _purpleLight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.20, w * 0.18, h * 0.24),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF9AC99A),
    );
    canvas.drawCircle(
      Offset(w * 0.66, h * 0.34),
      w * 0.10,
      Paint()..color = _purpleMid,
    );

    // Yellow aid box in front
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.42, w * 0.68, h * 0.42),
        const Radius.circular(4),
      ),
      Paint()..color = _yellowSoft,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.38, w * 0.72, h * 0.11),
        const Radius.circular(3),
      ),
      Paint()..color = _yellow,
    );

    // Subtle white heart emblem on box front
    _drawHeart(
      canvas,
      Offset(w * 0.50, h * 0.64),
      w * 0.20,
      h * 0.18,
      Colors.white,
    );
  }

  void _paintEnvironment(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Small yellow left leaf
    final leftLeaf = Path()
      ..moveTo(w * 0.48, h * 0.50)
      ..quadraticBezierTo(w * 0.24, h * 0.30, w * 0.24, h * 0.48)
      ..quadraticBezierTo(w * 0.32, h * 0.58, w * 0.48, h * 0.50);
    canvas.drawPath(leftLeaf, Paint()..color = _yellowSoft);

    // Larger golden-yellow right leaf
    final rightLeaf = Path()
      ..moveTo(w * 0.48, h * 0.54)
      ..quadraticBezierTo(w * 0.52, h * 0.18, w * 0.82, h * 0.20)
      ..quadraticBezierTo(w * 0.80, h * 0.52, w * 0.48, h * 0.54);
    canvas.drawPath(rightLeaf, Paint()..color = _yellow);

    // Stem
    canvas.drawLine(
      Offset(w * 0.48, h * 0.48),
      Offset(w * 0.48, h * 0.68),
      Paint()
        ..color = _yellow
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Purple soil mound at bottom
    final mound = Path()
      ..moveTo(w * 0.14, h * 0.80)
      ..quadraticBezierTo(w * 0.50, h * 0.54, w * 0.86, h * 0.80)
      ..close();
    canvas.drawPath(mound, Paint()..color = _purpleDark);
  }

  void _paintWorship(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Rounded purple square badge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.10, w * 0.80, h * 0.80),
        const Radius.circular(6),
      ),
      Paint()..color = _purpleMid,
    );

    // White house/temple roof outline inside
    final roofPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roofPath = Path()
      ..moveTo(w * 0.24, h * 0.46)
      ..lineTo(w * 0.50, h * 0.24)
      ..lineTo(w * 0.76, h * 0.46);
    canvas.drawPath(roofPath, roofPaint);

    // Praying / kneeling silhouette in warm cream/yellow
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.46),
      w * 0.08,
      Paint()..color = _cream,
    );
    final figurePath = Path()
      ..moveTo(w * 0.42, h * 0.76)
      ..lineTo(w * 0.66, h * 0.76)
      ..lineTo(w * 0.60, h * 0.56)
      ..lineTo(w * 0.46, h * 0.56)
      ..close();
    canvas.drawPath(figurePath, Paint()..color = _yellowSoft);
  }

  void _paintOrphanage(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Yellow house roof above
    final roofPaint = Paint()
      ..color = _yellowSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roofPath = Path()
      ..moveTo(w * 0.10, h * 0.40)
      ..lineTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.90, h * 0.40);
    canvas.drawPath(roofPath, roofPaint);

    // Left / rear smaller person
    canvas.drawCircle(
      Offset(w * 0.64, h * 0.46),
      w * 0.10,
      Paint()..color = _purpleMid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.50, h * 0.58, w * 0.28, h * 0.24),
        const Radius.circular(6),
      ),
      Paint()..color = _purpleMid,
    );

    // Foreground person
    canvas.drawCircle(
      Offset(w * 0.42, h * 0.52),
      w * 0.11,
      Paint()..color = _purpleDark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.64, w * 0.32, h * 0.24),
        const Radius.circular(7),
      ),
      Paint()..color = _purpleDark,
    );
  }

  void _paintAnimal(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Purple sitting dog silhouette facing right
    final dogPaint = Paint()
      ..color = _purpleDark
      ..style = PaintingStyle.fill;

    final dogBody = Path()
      ..moveTo(w * 0.26, h * 0.84)
      ..lineTo(w * 0.34, h * 0.44)
      ..quadraticBezierTo(w * 0.38, h * 0.22, w * 0.54, h * 0.20)
      ..lineTo(w * 0.72, h * 0.26)
      ..lineTo(w * 0.72, h * 0.36)
      ..lineTo(w * 0.58, h * 0.40)
      ..lineTo(w * 0.62, h * 0.84)
      ..close();
    canvas.drawPath(dogBody, dogPaint);

    // Golden-yellow heart on dog chest
    _drawHeart(
      canvas,
      Offset(w * 0.48, h * 0.58),
      w * 0.20,
      h * 0.18,
      _yellow,
    );

    // Small cross/paw accent bottom-right
    final crossPaint = Paint()
      ..color = _purpleMid
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.66, h * 0.78),
      Offset(w * 0.78, h * 0.78),
      crossPaint,
    );
    canvas.drawLine(
      Offset(w * 0.72, h * 0.72),
      Offset(w * 0.72, h * 0.84),
      crossPaint,
    );
  }

  void _drawHeart(
    Canvas canvas,
    Offset center,
    double hw,
    double hh,
    Color color,
  ) {
    final cx = center.dx;
    final top = center.dy - hh / 2;
    final bottom = center.dy + hh / 2;

    final path = Path()
      ..moveTo(cx, top + hh * 0.28)
      ..cubicTo(
        cx - hw * 0.10,
        top,
        cx - hw * 0.52,
        top,
        cx - hw * 0.52,
        top + hh * 0.40,
      )
      ..cubicTo(
        cx - hw * 0.52,
        top + hh * 0.68,
        cx - hw * 0.15,
        top + hh * 0.84,
        cx,
        bottom,
      )
      ..cubicTo(
        cx + hw * 0.15,
        top + hh * 0.84,
        cx + hw * 0.52,
        top + hh * 0.68,
        cx + hw * 0.52,
        top + hh * 0.40,
      )
      ..cubicTo(
        cx + hw * 0.52,
        top,
        cx + hw * 0.10,
        top,
        cx,
        top + hh * 0.28,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _KategoriIconPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
