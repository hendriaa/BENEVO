import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';

class ReportCampaignResult {
  final String reportType;
  final String reason;

  const ReportCampaignResult({
    required this.reportType,
    required this.reason,
  });
}

class ReportCampaignBottomSheet extends StatefulWidget {
  final String campaignTitle;

  const ReportCampaignBottomSheet({
    super.key,
    required this.campaignTitle,
  });

  static Future<ReportCampaignResult?> show(
    BuildContext context, {
    required String campaignTitle,
  }) {
    return showModalBottomSheet<ReportCampaignResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReportCampaignBottomSheet(campaignTitle: campaignTitle),
    );
  }

  @override
  State<ReportCampaignBottomSheet> createState() =>
      _ReportCampaignBottomSheetState();
}

class _ReportCampaignBottomSheetState extends State<ReportCampaignBottomSheet> {
  static const int _maxReasonLength = 100;

  static const List<String> _reportTypes = [
    'Dugaan penyalahgunaan Dana',
    'Foto atau Konten menyesatkan',
    'Informasi kampanye tidak jelas',
    'Indikasi Kampanye Palsu',
    'Lainnya',
  ];

  String? _selectedReportType;
  final TextEditingController _reasonController = TextEditingController();
  String? _validationError;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submitReport() {
    final reason = _reasonController.text.trim();
    if (_selectedReportType == null && reason.isEmpty) {
      setState(() {
        _validationError =
            'Pilih jenis laporan dan isi keterangan alasan terlebih dahulu.';
      });
      return;
    }
    if (_selectedReportType == null) {
      setState(() {
        _validationError = 'Pilih jenis laporan terlebih dahulu.';
      });
      return;
    }
    if (reason.isEmpty) {
      setState(() {
        _validationError = 'Isi keterangan alasan terlebih dahulu.';
      });
      return;
    }

    Navigator.of(context).pop(
      ReportCampaignResult(
        reportType: _selectedReportType!,
        reason: reason,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB9A6DE),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Sheet Title
              const Text(
                'Laporkan Kampanye',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF5D3A9E),
                ),
              ),
              const SizedBox(height: 10),

              // Campaign Title Highlight Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE5FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.campaignTitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF26183B),
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Report Type Label
              _buildRequiredLabel('Jenis laporan'),
              const SizedBox(height: 10),

              // Report Type Chips
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: _reportTypes.map((type) {
                  final isSelected = _selectedReportType == type;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedReportType = type;
                        _validationError = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFEFE5FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF7B52B8)
                              : const Color(0xFFC8BBE2),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Text(
                        type,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFF2B2338),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Reason Label
              _buildRequiredLabel('Keterangan Alasan'),
              const SizedBox(height: 8),

              // Reason Text Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _validationError != null &&
                            _reasonController.text.trim().isEmpty
                        ? const Color(0xFFE53935)
                        : const Color(0xFFC8BBE2),
                  ),
                ),
                child: TextField(
                  controller: _reasonController,
                  minLines: 4,
                  maxLines: 4,
                  maxLength: _maxReasonLength,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  onChanged: (_) {
                    setState(() {
                      _validationError = null;
                    });
                  },
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'berikan alasan anda',
                    hintStyle: TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFFBDB8C7),
                    ),
                    border: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Character Counter
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_reasonController.text.length}/$_maxReasonLength',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9E98AA),
                  ),
                ),
              ),

              if (_validationError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _validationError!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE53935),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // Privacy Disclaimer
              const Text(
                'Laporan yang dikirimkan kepada benevo untuk di tinjau, tidak menampilkan identitas anda kepada pihak berwenang benevo.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF6E677D),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),

              // Bottom Action Buttons: Batal & Kirim Laporan
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF3E2975),
                          side: const BorderSide(color: Color(0xFFD0C4E4)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _submitReport,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B52B8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Kirim Laporan',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequiredLabel(String label) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF26183B),
        ),
        children: [
          TextSpan(text: label),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: Color(0xFFE53935)),
          ),
        ],
      ),
    );
  }
}
