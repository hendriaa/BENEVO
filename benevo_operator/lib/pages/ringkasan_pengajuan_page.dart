import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/campaign_submission_data.dart';

/// Halaman Ringkasan Pengajuan Kampanye setelah pengiriman formulir.
class RingkasanPengajuanPage extends StatefulWidget {
  final CampaignSubmissionData submission;

  const RingkasanPengajuanPage({
    super.key,
    required this.submission,
  });

  @override
  State<RingkasanPengajuanPage> createState() => _RingkasanPengajuanPageState();
}

class _RingkasanPengajuanPageState extends State<RingkasanPengajuanPage> {
  static const Color _appBarPurple = Color(0xFF6130AD);
  static const Color _primaryPurple = Color(0xFF583393);
  static const Color _cardBorder = Color(0xFFE2DCEB);

  bool _expandNarrative = false;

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

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _appBarPurple,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          key: const ValueKey('ringkasan_back_button'),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Ringkasan Pengajuan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Status Kurasi Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEEC3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Menunggu kurasi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8C6800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Dikirim: ${s.submittedAt}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF7B7090),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 2. Kategori Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF7B7090),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DCF5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        s.category.name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 3. Tujuan Penggalangan Dana Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tujuan Penggalangan Dana',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Judul'),
                    Text(
                      s.summaryTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Target Dana'),
                    Text(
                      s.targetAmountFormatted,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSmallLabel('Durasi'),
                              Text(
                                '${s.durationDays} hari',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E192B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSmallLabel('Lokasi'),
                              Text(
                                s.location,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E192B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Penerima Manfaat'),
                    Text(
                      s.recipient,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Narasi Penggalangan Dana'),
                    const SizedBox(height: 2),
                    Text(
                      s.narrative,
                      maxLines: _expandNarrative ? null : 3,
                      overflow: _expandNarrative
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.38,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _expandNarrative = !_expandNarrative;
                        });
                      },
                      child: Text(
                        _expandNarrative ? 'Sembunyikan' : 'Selengkapnya',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 4. Rencana Dana Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rencana Dana',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...s.expensePlans.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF1E192B),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Rp ${CampaignSubmissionData.formatDotNumber(item.amount)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E192B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 14, color: _cardBorder),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF1E192B),
                          ),
                        ),
                        Text(
                          'Rp ${CampaignSubmissionData.formatDotNumber(s.totalExpensePlan)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E192B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 5. Metode Pencairan Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Metode Pencairan',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Bank'),
                    Text(
                      s.bankName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('No Virtual Account'),
                    Text(
                      s.virtualAccountNumber,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Atas Nama'),
                    Text(
                      s.accountHolderName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 6. Dokumentasi dan Gambar Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dokumentasi dan Gambar',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 1.65,
                      children: s.previewPhotoAssets.take(4).map((asset) {
                        return Image.asset(
                          asset,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFE6DCF5),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_outlined,
                                color: _primaryPurple,
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Foto KTP dan KK',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildVerifiedDocRow('KTP'),
                    const SizedBox(height: 6),
                    _buildVerifiedDocRow('KK'),
                    const SizedBox(height: 10),
                    const Text(
                      'Dokumen Pendukung',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '-',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 7. Three Checked Agreement Checkboxes
              _buildCheckedDeclaration(
                'Data yang saya isi sangat relevan dan sesuai untuk mengajukan galang dana',
              ),
              const SizedBox(height: 6),
              _buildCheckedDeclaration(
                'Gambar dan dokumen yang saya lampirkan valid',
              ),
              const SizedBox(height: 6),
              _buildCheckedDeclaration(
                'Saya setuju dengan S&K dan wajib membuat laporan LPJ',
              ),
              const SizedBox(height: 16),

              // 8. Kembali ke status button
              SizedBox(
                height: 42,
                child: OutlinedButton(
                  key: const ValueKey('kembali_ke_status_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _primaryPurple,
                    side: const BorderSide(color: _primaryPurple, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke status',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _primaryPurple,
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

  Widget _buildOutlinedCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _cardBorder, width: 1),
      ),
      child: child,
    );
  }

  Widget _buildSmallLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: Color(0xFF9A93A8),
        ),
      ),
    );
  }

  Widget _buildVerifiedDocRow(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFDCD6E7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E192B),
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              color: Color(0xFF7BE482),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              size: 10,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckedDeclaration(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: _primaryPurple,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.check_rounded,
            size: 12,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF4B445B),
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
