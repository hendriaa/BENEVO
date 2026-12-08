import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/operator_navigation.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import 'formulir_medis_page.dart';
import 'pilih_kategori_galang_dana_page.dart';

/// Halaman Pengajuan Menggalang Dana / Buka Kampanye untuk Mobile Operator BENEVO.
class PengajuanGalangDanaPage extends StatefulWidget {
  final String? operatorName;
  final VoidCallback? onSelectMedical;
  final ValueChanged<String>? onCategoryChosen;

  const PengajuanGalangDanaPage({
    super.key,
    this.operatorName,
    this.onSelectMedical,
    this.onCategoryChosen,
  });

  @override
  State<PengajuanGalangDanaPage> createState() =>
      _PengajuanGalangDanaPageState();
}

class _PengajuanGalangDanaPageState extends State<PengajuanGalangDanaPage> {
  static const Color _appBarPurple = Color(0xFF6233AD);
  static const Color _outlinePurple = Color(0xFF6233AD);
  static const Color _buttonTextPurple = Color(0xFF53358D);
  static const Color _greetingPurple = Color(0xFF6D529C);
  static const Color _subtitleGrey = Color(0xFFA79EB8);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _handleMedicalTap() {
    if (widget.onSelectMedical != null) {
      widget.onSelectMedical!();
      return;
    }
    _showMedicalRequirementsDialog();
  }

  void _showMedicalRequirementsDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24.0,
            vertical: 24.0,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Pastikan kamu orang yang berhak membuat galang dana dengan memiliki rincian persyaratan dokumen berikut :',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E192B),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildDialogBullet(
                    boldPrefix: 'KTP Kamu ',
                    text: 'sebagai penggalang dana',
                  ),
                  const SizedBox(height: 6),
                  _buildDialogBullet(
                    boldPrefix: 'Kartu Keluarga pasien',
                    text: '',
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 2, bottom: 6),
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF1E192B),
                          height: 1.35,
                        ),
                        children: [
                          TextSpan(text: '-  Jika Pasien belum ada KK, sertakan '),
                          TextSpan(
                            text: 'akta/\nSurat Keterangan Lahir',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildDialogBullet(
                    boldPrefix: 'Surat Keterangan Medis ',
                    text: 'dengan keterangan ',
                    boldSuffix: 'diagnosis/penyakit',
                  ),
                  const SizedBox(height: 6),
                  _buildDialogBullet(
                    boldPrefix: 'Hasil Pemeriksaan ',
                    text: '(lab, rontgen,dsb.)',
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECE4F6),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF7B5FB2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.info,
                            size: 16,
                            color: Color(0xFF583393),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF1E192B),
                                height: 1.35,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Disclaimer: ',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                TextSpan(
                                  text:
                                      'Pastikan bahwa setiap dokumen yang diunggah dalam galang dana ini telah melalui proses validasi. Dengan demikian, dokumen yang disertakan adalah asli dan dapat dipertanggungjawabkan.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      key: const ValueKey('medical_dialog_mengerti_button'),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => FormulirMedisPage(
                              operatorName: widget.operatorName,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF583393),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Mengerti',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogBullet({
    required String boldPrefix,
    required String text,
    String? boldSuffix,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '• ',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E192B),
          ),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF1E192B),
                height: 1.35,
              ),
              children: [
                TextSpan(
                  text: boldPrefix,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: text),
                if (boldSuffix != null)
                  TextSpan(
                    text: boldSuffix,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openOtherCategoryPage() async {
    final selected = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => PilihKategoriGalangDanaPage(
          operatorName: widget.operatorName,
        ),
      ),
    );
    if (selected != null && mounted) {
      widget.onCategoryChosen?.call(selected);
    }
  }

  void _onBottomNavTap(int index) {
    navigateOperatorTab(
      context,
      currentIndex: 1,
      targetIndex: index,
      operatorName: widget.operatorName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _appBarPurple,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          key: const ValueKey('pengajuan_back_button'),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Pengajuan Menggalang Dana',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Hai Orang Baik!',
              style: TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w700,
                color: _greetingPurple,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Kamu ingin menggalang dana untuk apa nih',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: _subtitleGrey,
              ),
            ),
            const SizedBox(height: 18),
            _buildOptionCard(
              cardKey: const ValueKey('medical_fundraiser_card'),
              buttonKey: const ValueKey('medical_fundraiser_button'),
              iconWidget: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF72519E),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const _YellowMedicalCrossIcon(),
              ),
              title:
                  'Galang dana bantuan untuk orang sakit dan keperluan medis',
              subtitle:
                  'khusus biaya pengobatan atau perawatan penyakit tertentu.',
              onTap: _handleMedicalTap,
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              cardKey: const ValueKey('other_fundraiser_card'),
              buttonKey: const ValueKey('other_fundraiser_button'),
              iconWidget: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEEB0),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFF72519E),
                  size: 20,
                ),
              ),
              title: 'Galang Dana untuk jenis bantuan lainnya',
              subtitle:
                  'serupa dengan jenis bantuan, bencana alam, pendidikan, kemanusiaan, dsb.',
              onTap: _openOtherCategoryPage,
            ),
          ],
        ),
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 1,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildOptionCard({
    required Key cardKey,
    required Key buttonKey,
    required Widget iconWidget,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      key: cardKey,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFF0EDF6),
          width: 0.8,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    iconWidget,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E192B),
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF6B6578),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    key: buttonKey,
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _buttonTextPurple,
                      side: const BorderSide(
                        color: _outlinePurple,
                        width: 1.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Buat galang dana',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _buttonTextPurple,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YellowMedicalCrossIcon extends StatelessWidget {
  const _YellowMedicalCrossIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(22, 22),
      painter: _YellowMedicalCrossPainter(),
    );
  }
}

class _YellowMedicalCrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF6CB46)
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final armLength = size.width * 0.78;
    final armThickness = size.width * 0.28;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: armThickness,
          height: armLength,
        ),
        const Radius.circular(2.5),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: armLength,
          height: armThickness,
        ),
        const Radius.circular(2.5),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
