import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/medical_submission_data.dart';
import 'dashboard_page.dart';
import 'ringkasan_pengajuan_medis_page.dart';

/// Halaman konfirmasi Pengajuan Terkirim untuk kategori Bantuan Orang Sakit / Keperluan Medis.
class PengajuanMedisTerkirimPage extends StatefulWidget {
  final MedicalSubmissionData submission;
  final String? operatorName;

  const PengajuanMedisTerkirimPage({
    super.key,
    required this.submission,
    this.operatorName,
  });

  @override
  State<PengajuanMedisTerkirimPage> createState() =>
      _PengajuanMedisTerkirimPageState();
}

class _PengajuanMedisTerkirimPageState
    extends State<PengajuanMedisTerkirimPage> {
  static const Color _appBarPurple = Color(0xFF6130AD);
  static const Color _primaryPurple = Color(0xFF583393);
  static const Color _secondaryLavender = Color(0xFFDCD5E9);
  static const Color _headingColor = Color(0xFF2D1E54);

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

  void _openRingkasan() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RingkasanPengajuanMedisPage(
          submission: widget.submission,
        ),
      ),
    );
  }

  void _backToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => DashboardPage(operatorName: widget.operatorName),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _appBarPurple,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'Pengajuan Terkirim',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),
              Center(
                child: Container(
                  width: 118,
                  height: 118,
                  decoration: const BoxDecoration(
                    color: Color(0xFF96D69E),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5BB967),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 52,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Pengajuan Berhasil\nterkirim',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _headingColor,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 12),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF6B6578),
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(text: 'Pengajuan Penggalangan Dana untuk '),
                    TextSpan(
                      text: widget.submission.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _headingColor,
                      ),
                    ),
                    const TextSpan(
                      text:
                          ' Admin akan memeriksa pengajuan kampanye anda dalam sekitar 1 × 24 jam',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusNode(label: 'Terkirim', isActive: true),
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.only(top: 12),
                        color: const Color(0xFFD5CEE0),
                      ),
                    ),
                    _buildStatusNode(label: 'Kurasi', isActive: false),
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.only(top: 12),
                        color: const Color(0xFFD5CEE0),
                      ),
                    ),
                    _buildStatusNode(label: 'Aktif', isActive: false),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Hasil kurasi dikirim lewat notifikasi : Aktif,\nRevisi (dengan catatan) Ditolak.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF8C859B),
                  height: 1.4,
                ),
              ),
              const Spacer(flex: 2),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  key: const ValueKey('med_lihat_ringkasan_button'),
                  onPressed: _openRingkasan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Lihat ringkasan pengajuan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  key: const ValueKey('med_kembali_beranda_button'),
                  onPressed: _backToHome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _secondaryLavender,
                    foregroundColor: _headingColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke beranda',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _headingColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusNode({
    required String label,
    required bool isActive,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? _primaryPurple : const Color(0xFFDFDAE7),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? _primaryPurple : const Color(0xFF9B95A8),
          ),
        ),
      ],
    );
  }
}
