import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/campaign_submission_data.dart';
import '../models/medical_submission_data.dart';
import '../widgets/bank_method_badge.dart';

/// Halaman Ringkasan Pengajuan Kampanye kategori Bantuan Orang Sakit / Keperluan Medis.
class RingkasanPengajuanMedisPage extends StatefulWidget {
  final MedicalSubmissionData submission;

  const RingkasanPengajuanMedisPage({
    super.key,
    required this.submission,
  });

  @override
  State<RingkasanPengajuanMedisPage> createState() =>
      _RingkasanPengajuanMedisPageState();
}

class _RingkasanPengajuanMedisPageState
    extends State<RingkasanPengajuanMedisPage> {
  static const Color _appBarPurple = Color(0xFF6130AD);
  static const Color _primaryPurple = Color(0xFF583393);
  static const Color _cardBorder = Color(0xFFE2DCEB);

  bool _expandStory = false;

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

    final displayDocs = List<CampaignDocumentFile>.from(s.documents);
    if (displayDocs.length < 3) {
      displayDocs.add(
        const CampaignDocumentFile(
          fileName: 'kartu_BPJS.jpg',
          fileSize: '1.5 MB',
          fileType: 'JPG',
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _appBarPurple,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          key: const ValueKey('med_ringkasan_back_button'),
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
              // 1. Status Card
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
                        s.summaryCategoryBadge,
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
                      s.title,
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
                                s.location.replaceAll(', ', ' / '),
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
                      s.patientName,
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
                      s.story,
                      maxLines: _expandStory ? null : 3,
                      overflow: _expandStory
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
                      onTap: () => setState(() => _expandStory = !_expandStory),
                      child: Text(
                        _expandStory ? 'Sembunyikan' : 'Selengkapnya',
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

              // 4. Data Pasien Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data Pasien',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Pasien'),
                    Text(
                      s.patientName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Rumah Sakit'),
                    Text(
                      s.hospitalName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('Diagnosis'),
                    Text(
                      s.summaryDiagnosis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 5. Rencana Dana Card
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                          s.targetAmountFormatted,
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

              // 6. Metode Pencairan Card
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
                      '${s.bankMethod.replaceAll(' (VA)', '')} Virtual Account',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSmallLabel('No Virtual Account'),
                    Text(
                      s.accountNumber,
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

              // 7. Dokumen wajib Card
              _buildOutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dokumen wajib',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(displayDocs.length, (index) {
                      final doc = displayDocs[index];
                      return Container(
                        margin: EdgeInsets.only(
                          bottom: index < displayDocs.length - 1 ? 6 : 0,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEEAF4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            DocumentTypeBadge(fileType: doc.fileType),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E192B),
                                    ),
                                  ),
                                  Text(
                                    doc.fileSize,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: Color(0xFF7B7090),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 8. Solid purple Kembali button
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  key: const ValueKey('med_ringkasan_kembali_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontSize: 13,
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
}
