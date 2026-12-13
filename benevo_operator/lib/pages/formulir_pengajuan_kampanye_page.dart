import 'dart:io' show File, Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/campaign_submission_data.dart';
import '../services/operator_api_service.dart';
import '../widgets/kategori_galang_dana_icon.dart';
import 'pengajuan_terkirim_page.dart';

/// Halaman Formulir Pengajuan Kampanye 4 langkah (Tujuan, Rencana, Dokumen, Review)
/// mengikuti format formulir Bencana Alam untuk semua kategori non-medis.
class FormulirPengajuanKampanyePage extends StatefulWidget {
  final KategoriGalangDanaItem category;
  final String? operatorName;
  final bool startEmpty;

  const FormulirPengajuanKampanyePage({
    super.key,
    required this.category,
    this.operatorName,
    this.startEmpty = false,
  });

  @override
  State<FormulirPengajuanKampanyePage> createState() =>
      _FormulirPengajuanKampanyePageState();
}

class _FormulirPengajuanKampanyePageState
    extends State<FormulirPengajuanKampanyePage> {
  static const Color _appBarPurple = Color(0xFF6130AD);
  static const Color _primaryPurple = Color(0xFF583393);
  static const Color _darkButtonPurple = Color(0xFF4A2580);
  static const Color _secondaryLavender = Color(0xFFDCD5E9);
  static const Color _mutedGrey = Color(0xFFA7A2B2);
  static const Color _borderColor = Color(0xFFD9D4E3);
  static const Color _hintColor = Color(0xFFB7B2C2);
  static const Color _headingColor = Color(0xFF2D1E4E);

  int _currentStep = 1;

  late final CampaignCategoryPreset _preset;
  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _locationController;
  late final TextEditingController _recipientController;
  late final TextEditingController _narrativeController;

  String _startDate = '';
  String _endDate = '';

  final List<_ExpenseControllers> _expenseRows = [];

  String? _thumbnailName;
  String? _thumbnailPath;
  final List<CampaignDocumentFile> _documents = [];
  bool _isSubmitting = false;

  bool get _useLiveApi {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    _preset = CampaignCategoryPreset.forCategory(widget.category);

    if (widget.startEmpty || _useLiveApi) {
      _titleController = TextEditingController();
      _targetController = TextEditingController();
      _locationController = TextEditingController();
      _recipientController = TextEditingController();
      _narrativeController = TextEditingController();
      _expenseRows.add(_ExpenseControllers(title: '', amount: '0'));
    } else {
      _titleController = TextEditingController(text: _preset.title);
      _targetController = TextEditingController(
        text:
            'Rp ${CampaignSubmissionData.formatDotNumber(_preset.targetAmount)}',
      );
      _startDate = _preset.startDate;
      _endDate = _preset.endDate;
      _locationController = TextEditingController(text: _preset.location);
      _recipientController = TextEditingController(text: _preset.recipient);
      _narrativeController = TextEditingController(text: _preset.narrative);

      for (final item in _preset.expensePlans) {
        _expenseRows.add(
          _ExpenseControllers(
            title: item.title,
            amount: CampaignSubmissionData.formatDotNumber(item.amount),
          ),
        );
      }
      _thumbnailName = 'thumbnail_kampanye.jpg';
      _documents.addAll(const [
        CampaignDocumentFile(
          fileName: 'timestamp_lokasi.png',
          fileSize: '1.2 MB',
          fileType: 'PNG',
        ),
        CampaignDocumentFile(
          fileName: 'rencana_penggunaan_biaya.pdf',
          fileSize: '2 MB',
          fileType: 'PDF',
        ),
      ]);
    }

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
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _locationController.dispose();
    _recipientController.dispose();
    _narrativeController.dispose();
    for (final row in _expenseRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleNext() {
    if (_currentStep == 1) {
      if (_titleController.text.trim().length < 10) {
        _showValidationMessage('Judul Kampanye minimal 10 karakter.');
        return;
      }
      if (CampaignSubmissionData.parseNominal(_targetController.text) <= 0) {
        _showValidationMessage('Target Dana wajib diisi dengan nominal valid.');
        return;
      }
      if (_startDate.isEmpty || _endDate.isEmpty) {
        _showValidationMessage('Tanggal Mulai dan Selesai wajib dipilih.');
        return;
      }
      if (_locationController.text.trim().isEmpty) {
        _showValidationMessage('Lokasi kampanye wajib diisi.');
        return;
      }
      if (_recipientController.text.trim().isEmpty) {
        _showValidationMessage('Penerima Donasi wajib diisi.');
        return;
      }
      if (_narrativeController.text.trim().isEmpty) {
        _showValidationMessage('Narasi Penggalangan Dana wajib diisi.');
        return;
      }
    } else if (_currentStep == 2) {
      final hasExpense = _expenseRows.any(
        (r) =>
            r.titleController.text.trim().isNotEmpty &&
            CampaignSubmissionData.parseNominal(r.amountController.text) > 0,
      );
      if (!hasExpense) {
        _showValidationMessage(
          'Isi minimal 1 rencana pengeluaran dengan nominal valid.',
        );
        return;
      }
    } else if (_currentStep == 3) {
      if (_thumbnailName == null || _documents.isEmpty) {
        _showValidationMessage(
          'Lengkapi Thumbnail Kampanye dan minimal 1 dokumen pendukung.',
        );
        return;
      }
    }

    if (_currentStep < 4) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _showValidationMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD32F2F),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = DateTime(2026, 10, isStart ? 1 : 20);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _headingColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;
    final formatted =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    setState(() {
      if (isStart) {
        _startDate = formatted;
      } else {
        _endDate = formatted;
      }
    });
  }

  void _addExpenseRow() {
    setState(() {
      _expenseRows.add(_ExpenseControllers(title: '', amount: '0'));
    });
  }

  void _removeExpenseRow(int index) {
    setState(() {
      if (_expenseRows.length > 1) {
        final removed = _expenseRows.removeAt(index);
        removed.dispose();
      } else {
        _expenseRows[0].titleController.clear();
        _expenseRows[0].amountController.text = '0';
      }
    });
  }

  Future<void> _toggleDummyThumbnail() async {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      setState(() {
        _thumbnailName = 'thumbnail_kampanye.jpg';
      });
      return;
    }

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (files.isEmpty || !mounted) return;
    final picked = files.first;
    setState(() {
      _thumbnailName = picked.name;
      _thumbnailPath = picked.path;
    });
  }

  Future<void> _addDummyDocument() async {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      setState(() {
        if (_documents.isEmpty) {
          _documents.addAll(const [
            CampaignDocumentFile(
              fileName: 'timestamp_lokasi.png',
              fileSize: '1.2 MB',
              fileType: 'PNG',
            ),
            CampaignDocumentFile(
              fileName: 'rencana_penggunaan_biaya.pdf',
              fileSize: '2 MB',
              fileType: 'PDF',
            ),
          ]);
        } else if (_documents.length < 5) {
          _documents.add(
            CampaignDocumentFile(
              fileName: 'dokumen_pendukung_${_documents.length + 1}.pdf',
              fileSize: '1.5 MB',
              fileType: 'PDF',
            ),
          );
        }
      });
      return;
    }

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (files.isEmpty || !mounted) return;

    final remaining = (5 - _documents.length).clamp(0, 5);
    final picked = files.take(remaining).map((f) {
      final ext = (f.extension ?? 'PDF').toUpperCase();
      final fileSize = f.path != null ? File(f.path!).lengthSync() : 0;
      final sizeLabel = fileSize >= 1048576
          ? '${(fileSize / 1048576).toStringAsFixed(1)} MB'
          : '${(fileSize / 1024).ceil()} KB';
      return CampaignDocumentFile(
        fileName: f.name,
        fileSize: sizeLabel,
        fileType: ext,
        filePath: f.path,
      );
    }).toList();

    setState(() {
      _documents.addAll(picked);
    });
  }

  int get _requiredCompletedCount {
    int count = 0;
    if (_thumbnailName != null) count++;
    if (_documents.isNotEmpty) count++;
    return count;
  }

  String get _summaryTitle {
    final entered = _titleController.text.trim();
    if (entered.isEmpty) return _preset.summaryTitle;
    if (entered == _preset.title) return _preset.summaryTitle;
    return entered;
  }

  int get _parsedTargetAmount {
    final val = CampaignSubmissionData.parseNominal(_targetController.text);
    return val > 0 ? val : _preset.targetAmount;
  }

  String get _formattedTargetAmount =>
      'Rp ${CampaignSubmissionData.formatDotNumber(_parsedTargetAmount)}';

  int get _durationDays {
    if (_startDate.isEmpty || _endDate.isEmpty) return 20;
    return CampaignSubmissionData.computeDurationDays(_startDate, _endDate);
  }

  CampaignSubmissionData _buildSubmissionData() {
    final expenses = _expenseRows
        .where((e) => e.titleController.text.trim().isNotEmpty)
        .map(
          (e) => CampaignExpensePlanItem(
            title: e.titleController.text.trim(),
            amount: CampaignSubmissionData.parseNominal(e.amountController.text),
          ),
        )
        .toList();

    return CampaignSubmissionData(
      category: widget.category,
      title: _titleController.text.trim(),
      summaryTitle: _summaryTitle,
      targetAmountFormatted: _formattedTargetAmount,
      targetAmount: _parsedTargetAmount,
      startDate: _startDate.isEmpty ? _preset.startDate : _startDate,
      endDate: _endDate.isEmpty ? _preset.endDate : _endDate,
      durationDays: _durationDays,
      location: _locationController.text.trim(),
      recipient: _recipientController.text.trim(),
      narrative: _narrativeController.text.trim(),
      expensePlans: expenses.isEmpty ? _preset.expensePlans : expenses,
      thumbnailName: _thumbnailName,
      documents: List<CampaignDocumentFile>.from(_documents),
      photoCount: _thumbnailName != null ? 5 : 0,
      submittedAt: '30 September 2026, 18:38',
      bankName: 'BCA Virtual Account',
      virtualAccountNumber: '8900 1234 5678 9012',
      accountHolderName: 'Vinka Fatma',
      previewPhotoAssets: _preset.previewPhotoAssets,
    );
  }

  Future<void> _submitCampaign() async {
    if (_isSubmitting) return;
    final submission = _buildSubmissionData();

    if (!_useLiveApi) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => PengajuanTerkirimPage(
            submission: submission,
            operatorName: widget.operatorName,
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final saved = await OperatorApiService.instance.submitRegularCampaign(
        submission: submission,
        thumbnailFilePath: _thumbnailPath,
        documentFilePaths: _documents
            .map((d) => d.filePath)
            .whereType<String>()
            .toList(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => PengajuanTerkirimPage(
            submission: saved,
            operatorName: widget.operatorName,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showValidationMessage(e.toString());
    }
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
          key: const ValueKey('form_back_button'),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: _handleBack,
        ),
        title: Text(
          widget.category.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildStepper(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: _buildCurrentStepBody(),
              ),
            ),
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepper() {
    const labels = ['Tujuan', 'Rencana', 'Dokumen', 'Review'];
    final children = <Widget>[];

    for (int index = 0; index < labels.length; index++) {
      final stepNumber = index + 1;
      final bool isActive = stepNumber == _currentStep;
      final bool isReached = stepNumber <= _currentStep;
      final bool isConnectorActive = stepNumber < _currentStep;

      children.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isReached ? _primaryPurple : _mutedGrey,
              ),
              alignment: Alignment.center,
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              labels[index],
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isReached ? _primaryPurple : _mutedGrey,
              ),
            ),
          ],
        ),
      );

      if (index < labels.length - 1) {
        children.add(
          Container(
            width: 16,
            height: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color:
                isConnectorActive ? _primaryPurple : const Color(0xFFCFCAD8),
          ),
        );
      }
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: children,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentStepBody() {
    switch (_currentStep) {
      case 1:
        return _buildStep1Tujuan();
      case 2:
        return _buildStep2Rencana();
      case 3:
        return _buildStep3Dokumen();
      case 4:
        return _buildStep4Review();
      default:
        return const SizedBox.shrink();
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 1: Tujuan Penggalangan Dana
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep1Tujuan() {
    final wordCount =
        CampaignSubmissionData.countWords(_narrativeController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeaderWithAsterisk('Tujuan Penggalangan Dana'),
        const SizedBox(height: 12),
        const _FieldLabelWithAsterisk('Judul Kampanye'),
        const SizedBox(height: 6),
        _buildOutlinedTextField(
          fieldKey: const ValueKey('form_judul_field'),
          controller: _titleController,
          hintText: 'Minimal 10 Karakter',
        ),
        const SizedBox(height: 12),
        const _FieldLabelWithAsterisk('Target Dana'),
        const SizedBox(height: 6),
        _buildOutlinedTextField(
          fieldKey: const ValueKey('form_target_field'),
          controller: _targetController,
          hintText: 'Ketik Nominal',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FieldLabelWithAsterisk('Mulai'),
                  const SizedBox(height: 6),
                  _buildDateField(
                    fieldKey: const ValueKey('form_mulai_field'),
                    value: _startDate,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FieldLabelWithAsterisk('Selesai'),
                  const SizedBox(height: 6),
                  _buildDateField(
                    fieldKey: const ValueKey('form_selesai_field'),
                    value: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _FieldLabelWithAsterisk('Lokasi'),
        const SizedBox(height: 6),
        _buildOutlinedTextField(
          fieldKey: const ValueKey('form_lokasi_field'),
          controller: _locationController,
          hintText: 'Provinsi, Kabupaten/Kota',
        ),
        const SizedBox(height: 12),
        const _FieldLabelWithAsterisk('Penerima Donasi'),
        const SizedBox(height: 6),
        _buildOutlinedTextField(
          fieldKey: const ValueKey('form_penerima_field'),
          controller: _recipientController,
          hintText: 'Nama individu, kelompok, atau lembaga penerima',
        ),
        const SizedBox(height: 12),
        const _FieldLabelWithAsterisk('Narasi Penggalangan Dana'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('form_narasi_field'),
                controller: _narrativeController,
                minLines: 4,
                maxLines: 9,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.38,
                  color: Color(0xFF1E192B),
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Sampaikan narasi untuk penggalangan dana',
                  hintStyle: TextStyle(
                    fontSize: 11,
                    color: _hintColor,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$wordCount/300',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF9A93A8),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFAA9FC3),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_rounded,
                color: Color(0xFFD32F2F),
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Catatan: Perubahan kategori di langkah berikutnya akan mereset form data penerima manfaat dan prasyarat dokumen wajib yang telah diisi.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF1E192B),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOutlinedTextField({
    required Key fieldKey,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 11.5,
          color: Color(0xFF1E192B),
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          hintText: hintText,
          hintStyle: const TextStyle(
            fontSize: 11.5,
            color: _hintColor,
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required Key fieldKey,
    required String value,
    required VoidCallback onTap,
  }) {
    final bool isEmpty = value.isEmpty;

    return InkWell(
      key: fieldKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _borderColor, width: 1),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: Color(0xFF7C748C),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isEmpty ? 'dd/mm/yyyy' : value,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isEmpty ? _hintColor : const Color(0xFF1E192B),
                ),
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: Color(0xFF6E6680),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 2: Rencana Penggalangan Dana
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep2Rencana() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _SectionHeaderWithAsterisk('Rencana Penggalangan Dana'),
            ),
            const SizedBox(width: 8),
            InkWell(
              key: const ValueKey('add_expense_row_button'),
              onTap: _addExpenseRow,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _darkButtonPurple,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _expenseRows.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final row = _expenseRows[index];
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFFDCD6E7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengeluaran #${index + 1}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF7B7090),
                            ),
                          ),
                          const SizedBox(height: 2),
                          TextField(
                            key: ValueKey('expense_title_$index'),
                            controller: row.titleController,
                            maxLines: null,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4A3D66),
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Masukkan rincian...',
                              hintStyle: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF9A90AE),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 1.2,
                    height: 36,
                    color: Colors.white,
                  ),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        child: Row(
                          children: [
                            const Text(
                              'Rp',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF5A4E75),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TextField(
                                key: ValueKey('expense_amount_$index'),
                                controller: row.amountController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF4A3D66),
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              key: ValueKey('delete_expense_$index'),
                              onTap: () => _removeExpenseRow(index),
                              borderRadius: BorderRadius.circular(12),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                size: 16,
                                color: Color(0xFF7B7090),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            );
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 3: Dokumen
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep3Dokumen() {
    final completed = _requiredCompletedCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Dokumen wajib',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: _headingColor,
              ),
            ),
            Text(
              '$completed dari 2 wajib',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: completed / 2.0,
            minHeight: 6,
            backgroundColor: const Color(0xFFE4DDF0),
            valueColor: const AlwaysStoppedAnimation<Color>(_primaryPurple),
          ),
        ),
        const SizedBox(height: 12),

        // Thumbnail Kampanye Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CardHeaderWithAsterisk('Thumbnail Kampanye'),
              const SizedBox(height: 4),
              const Text(
                'Foto utama yang tampil di halaman kampanye. Gunakan foto yang jelas dan relevan. Format JPG atau PNG, rasio 16:9, maksimal 2 MB.',
                style: TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF4B445B),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('thumbnail_upload_box'),
                onTap: _toggleDummyThumbnail,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 155,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBB1C9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF8C7EA3),
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 32,
                              color: _primaryPurple,
                            ),
                            if (_thumbnailName == null) ...[
                              const SizedBox(height: 4),
                              const Text(
                                'Pilih thumbnail',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: _headingColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (_thumbnailName != null)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            key: const ValueKey('remove_thumbnail_button'),
                            onTap: () {
                              setState(() {
                                _thumbnailName = null;
                              });
                            },
                            child: const Icon(
                              Icons.cancel_outlined,
                              size: 16,
                              color: _primaryPurple,
                            ),
                          ),
                        ),
                      if (_thumbnailName != null)
                        Positioned(
                          bottom: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF84789B),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _thumbnailName!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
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
        ),
        const SizedBox(height: 12),

        // Unggah dokumen pendukung Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CardHeaderWithAsterisk('Unggah dokumen pendukung'),
              const SizedBox(height: 4),
              const Text(
                'Unggah semua dokumen yang diperlukan. Format PDF, JPG, atau PNG, maksimal 2 MB per file.',
                style: TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF4B445B),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('upload_document_box'),
                onTap: _addDummyDocument,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 82,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBB1C9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF8C7EA3),
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.file_upload_outlined,
                        size: 22,
                        color: Color(0xFF4B3D6B),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pilih file atau foto',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _headingColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // File yang terunggah Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'File yang terunggah (${_documents.length})',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4B445B),
                ),
              ),
              if (_documents.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...List.generate(_documents.length, (index) {
                  final doc = _documents[index];
                  return Container(
                    margin: EdgeInsets.only(
                      bottom: index < _documents.length - 1 ? 8 : 0,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 26,
                          decoration: BoxDecoration(
                            color: _primaryPurple,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            doc.fileType,
                            style: const TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
                        InkWell(
                          key: ValueKey('remove_uploaded_doc_$index'),
                          onTap: () {
                            setState(() {
                              _documents.removeAt(index);
                            });
                          },
                          child: const Icon(
                            Icons.cancel,
                            size: 16,
                            color: Color(0xFF5B5170),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 4: Review
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep4Review() {
    final rows = <(String, String)>[
      ('Kategori', widget.category.name),
      ('Judul', _summaryTitle),
      ('Target Dana', _formattedTargetAmount),
      ('Durasi', '$_durationDays hari'),
      (
        'Lokasi',
        _locationController.text.trim().isEmpty
            ? _preset.location
            : _locationController.text.trim(),
      ),
      ('Dokumen', '${_documents.length} file valid'),
      ('Gambar', '${_thumbnailName != null ? 5 : 0} foto Valid'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFCABCE2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_rounded,
                size: 16,
                color: _headingColor,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Semua Data Wajib terisi dengan lengkap!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _headingColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC5B7DC), width: 1),
          ),
          child: Column(
            children: List.generate(rows.length, (index) {
              final (label, value) = rows[index];
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: index < rows.length - 1
                      ? const Border(
                          bottom: BorderSide(
                            color: Color(0xFFE7E1F1),
                            width: 1,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF7B7090),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _headingColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar() {
    if (_currentStep == 4) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 44,
              child: ElevatedButton(
                key: const ValueKey('review_submit_button'),
                onPressed: _isSubmitting ? null : _submitCampaign,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Setuju dan Lanjutkan',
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
                key: const ValueKey('review_back_button'),
                onPressed: _handleBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secondaryLavender,
                  foregroundColor: _headingColor,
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
                    color: _headingColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: ElevatedButton(
                key: const ValueKey('form_prev_button'),
                onPressed: _handleBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secondaryLavender,
                  foregroundColor: _headingColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Halaman sebelumnya',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _headingColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 40,
              child: ElevatedButton(
                key: const ValueKey('form_next_button'),
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Halaman Berikutnya',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseControllers {
  final TextEditingController titleController;
  final TextEditingController amountController;

  _ExpenseControllers({
    required String title,
    required String amount,
  })  : titleController = TextEditingController(text: title),
        amountController = TextEditingController(text: amount);

  void dispose() {
    titleController.dispose();
    amountController.dispose();
  }
}

class _SectionHeaderWithAsterisk extends StatelessWidget {
  final String text;

  const _SectionHeaderWithAsterisk(this.text);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2D1E4E),
        ),
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: '*',
            style: TextStyle(color: Color(0xFFD32F2F)),
          ),
        ],
      ),
    );
  }
}

class _FieldLabelWithAsterisk extends StatelessWidget {
  final String text;

  const _FieldLabelWithAsterisk(this.text);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Color(0xFF624794),
        ),
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: '*',
            style: TextStyle(color: Color(0xFFD32F2F)),
          ),
        ],
      ),
    );
  }
}

class _CardHeaderWithAsterisk extends StatelessWidget {
  final String text;

  const _CardHeaderWithAsterisk(this.text);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E192B),
        ),
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: '*',
            style: TextStyle(color: Color(0xFFD32F2F)),
          ),
        ],
      ),
    );
  }
}
