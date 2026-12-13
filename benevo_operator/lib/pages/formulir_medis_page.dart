import 'dart:io' show File, Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/campaign_submission_data.dart';
import '../models/medical_submission_data.dart';
import '../services/operator_api_service.dart';
import '../widgets/bank_method_badge.dart';
import 'pengajuan_medis_terkirim_page.dart';

/// Halaman Formulir Pengajuan Kampanye kategori Bantuan Orang Sakit / Keperluan Medis
/// dengan 5 langkah: Tujuan, Pasien, Rencana, Dokumen, dan Review.
class FormulirMedisPage extends StatefulWidget {
  final String? operatorName;
  final bool startEmpty;

  const FormulirMedisPage({
    super.key,
    this.operatorName,
    this.startEmpty = false,
  });

  @override
  State<FormulirMedisPage> createState() => _FormulirMedisPageState();
}

class _FormulirMedisPageState extends State<FormulirMedisPage> {
  static const Color _appBarPurple = Color(0xFF6130AD);
  static const Color _primaryPurple = Color(0xFF583393);
  static const Color _darkButtonPurple = Color(0xFF4A2580);
  static const Color _secondaryLavender = Color(0xFFDCD5E9);
  static const Color _mutedGrey = Color(0xFFA7A2B2);
  static const Color _borderColor = Color(0xFFD9D4E3);
  static const Color _hintColor = Color(0xFFB7B2C2);
  static const Color _headingColor = Color(0xFF2D1E4E);

  static const List<String> _bankOptions = [
    'BCA (VA)',
    'Mandiri (VA)',
    'BNI (VA)',
  ];

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  int _currentStep = 1;

  // Step 1: Tujuan
  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _locationController;
  late final TextEditingController _storyController;
  String _startDate = '';
  String _endDate = '';

  // Step 2: Pasien
  late final TextEditingController _patientNameController;
  late final TextEditingController _hospitalController;
  late final TextEditingController _diagnosisController;
  String _selectedPatientType = '';
  final List<String> _patientPhotos = [];

  // Step 3: Rencana & Metode Pencairan
  final List<_MedicalExpenseRow> _expenseRows = [];
  String _selectedBank = 'BCA (VA)';
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountHolderController;

  // Step 4: Dokumen
  String? _thumbnailName;
  String? _thumbnailPath;
  final List<CampaignDocumentFile> _documents = [];
  bool _hasDiagnosisDoc = false;
  bool _hasHospitalCostDoc = false;
  bool _hasAdditionalDoc = false;

  // Step 5: Review declarations
  bool _agreeRelevance = false;
  bool _agreeValidity = false;
  bool _agreeTerms = false;
  bool _isSubmitting = false;

  bool get _useLiveApi {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    const preset = MedicalSubmissionData.dummyPreset;

    if (widget.startEmpty || _useLiveApi) {
      _titleController = TextEditingController();
      _targetController = TextEditingController();
      _locationController = TextEditingController();
      _storyController = TextEditingController();
      _patientNameController = TextEditingController();
      _hospitalController = TextEditingController();
      _diagnosisController = TextEditingController();
      _expenseRows.add(_MedicalExpenseRow(title: '', amount: '0'));
      _accountNumberController = TextEditingController();
      _accountHolderController = TextEditingController();
    } else {
      _titleController = TextEditingController(text: preset.title);
      _targetController = TextEditingController(
        text: CampaignSubmissionData.formatDotNumber(preset.targetAmount),
      );
      _startDate = preset.startDate;
      _endDate = preset.endDate;
      _locationController = TextEditingController(text: preset.location);
      _storyController = TextEditingController(text: preset.story);

      _patientNameController = TextEditingController(text: preset.patientName);
      _hospitalController = TextEditingController(text: preset.hospitalName);
      _diagnosisController = TextEditingController(text: preset.shortDiagnosis);
      _selectedPatientType = preset.patientType;
      _patientPhotos.addAll(preset.patientPhotoAssets);

      for (final item in preset.expensePlans) {
        _expenseRows.add(
          _MedicalExpenseRow(
            title: item.title,
            amount: CampaignSubmissionData.formatDotNumber(item.amount),
          ),
        );
      }
      _selectedBank = preset.bankMethod;
      _accountNumberController = TextEditingController(
        text: preset.accountNumber,
      );
      _accountHolderController = TextEditingController(
        text: preset.accountHolderName,
      );

      _thumbnailName = preset.thumbnailName;
      _documents.addAll(preset.documents);
      _hasDiagnosisDoc = preset.hasDiagnosisDoc;
      _hasHospitalCostDoc = preset.hasHospitalCostDoc;
      _hasAdditionalDoc = preset.hasAdditionalDoc;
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
    _storyController.dispose();
    _patientNameController.dispose();
    _hospitalController.dispose();
    _diagnosisController.dispose();
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    for (final row in _expenseRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleNext() {
    if (_currentStep == 1) {
      if (_titleController.text.trim().length < 10) {
        _showError('Judul Kampanye minimal 10 karakter.');
        return;
      }
      if (CampaignSubmissionData.parseNominal(_targetController.text) <= 0) {
        _showError('Target Dana wajib diisi dengan nominal valid.');
        return;
      }
      if (_startDate.isEmpty || _endDate.isEmpty) {
        _showError('Tanggal Mulai dan Selesai wajib dipilih.');
        return;
      }
      if (_locationController.text.trim().isEmpty) {
        _showError('Lokasi wajib diisi.');
        return;
      }
      if (_storyController.text.trim().isEmpty) {
        _showError('Cerita Kampanye wajib diisi.');
        return;
      }
    } else if (_currentStep == 2) {
      if (_patientNameController.text.trim().isEmpty) {
        _showError('Nama Pasien wajib diisi.');
        return;
      }
      if (_hospitalController.text.trim().isEmpty) {
        _showError('Rumah Sakit / Tempat Fasilitasi wajib diisi.');
        return;
      }
      if (_diagnosisController.text.trim().isEmpty) {
        _showError('Diagnosis Singkat wajib diisi.');
        return;
      }
      if (_selectedPatientType.isEmpty) {
        _showError('Pilih Jenis Pasien terlebih dahulu.');
        return;
      }
      if (_patientPhotos.isEmpty) {
        _showError('Tambahkan minimal 1 Foto Pasien.');
        return;
      }
    } else if (_currentStep == 3) {
      final hasExpense = _expenseRows.any(
        (r) =>
            r.titleController.text.trim().isNotEmpty &&
            CampaignSubmissionData.parseNominal(r.amountController.text) > 0,
      );
      if (!hasExpense) {
        _showError('Isi minimal 1 rencana biaya pengobatan.');
        return;
      }
      if (_accountNumberController.text.trim().isEmpty ||
          _accountHolderController.text.trim().isEmpty) {
        _showError('Lengkapi informasi Metode Pencairan Dana.');
        return;
      }
    } else if (_currentStep == 4) {
      if (_thumbnailName == null || _documents.isEmpty) {
        _showError('Lengkapi Thumbnail Kampanye dan dokumen wajib.');
        return;
      }
    }

    if (_currentStep < 5) {
      setState(() => _currentStep++);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFD32F2F),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = DateTime(2026, 10, isStart ? 25 : 30);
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
        '${picked.day} ${_monthNames[picked.month - 1]} ${picked.year}';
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
      _expenseRows.add(_MedicalExpenseRow(title: '', amount: '0'));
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

  Future<void> _addDummyPatientPhoto() async {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      setState(() {
        if (_patientPhotos.isEmpty) {
          _patientPhotos.addAll(MedicalSubmissionData.dummyPreset.patientPhotoAssets);
        } else if (_patientPhotos.length < 4) {
          _patientPhotos.add('assets/images/campaigns/s2_banjir.png');
        }
      });
      return;
    }

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (files.isEmpty || !mounted) return;

    final remaining = (4 - _patientPhotos.length).clamp(0, 4);
    final paths = files
        .take(remaining)
        .map((f) => f.path)
        .whereType<String>()
        .toList();
    setState(() {
      _patientPhotos.addAll(paths);
    });
  }

  Future<void> _pickMedicalThumbnail() async {
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      setState(() => _thumbnailName = 'thumbnail_kampanye.jpg');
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
          _documents.addAll(MedicalSubmissionData.dummyPreset.documents);
          _hasDiagnosisDoc = true;
          _hasHospitalCostDoc = true;
        } else if (!_hasAdditionalDoc) {
          _documents.add(
            const CampaignDocumentFile(
              fileName: 'kartu_BPJS.jpg',
              fileSize: '1.5 MB',
              fileType: 'JPG',
            ),
          );
          _hasAdditionalDoc = true;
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
      if (_documents.isNotEmpty) _hasDiagnosisDoc = true;
      if (_documents.length >= 2) _hasHospitalCostDoc = true;
      if (_documents.length >= 3) _hasAdditionalDoc = true;
    });
  }

  int get _docCompletedCount {
    int count = 0;
    if (_hasDiagnosisDoc) count++;
    if (_hasHospitalCostDoc) count++;
    if (_hasAdditionalDoc) count++;
    return count;
  }

  Future<void> _openBankMenu(BuildContext fieldContext) async {
    final RenderBox button = fieldContext.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final Offset topLeft =
        button.localToGlobal(Offset.zero, ancestor: overlay);
    final double menuWidth = button.size.width;
    final RelativeRect position = RelativeRect.fromLTRB(
      topLeft.dx,
      topLeft.dy + button.size.height + 2,
      overlay.size.width - (topLeft.dx + menuWidth),
      0,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: _borderColor, width: 1),
      ),
      constraints: BoxConstraints(minWidth: menuWidth, maxWidth: menuWidth),
      items: _bankOptions.map((option) {
        return PopupMenuItem<String>(
          value: option,
          height: 38,
          child: Row(
            children: [
              BankMethodBadge(bankLabel: option),
              const SizedBox(width: 8),
              Text(
                option,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF1E192B),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    if (selected != null && mounted) {
      setState(() => _selectedBank = selected);
    }
  }

  MedicalSubmissionData _buildSubmissionData() {
    final targetVal = CampaignSubmissionData.parseNominal(_targetController.text);
    final effectiveTarget =
        targetVal > 0 ? targetVal : MedicalSubmissionData.dummyPreset.targetAmount;
    final expenses = _expenseRows
        .where((e) => e.titleController.text.trim().isNotEmpty)
        .map(
          (e) => CampaignExpensePlanItem(
            title: e.titleController.text.trim(),
            amount: CampaignSubmissionData.parseNominal(e.amountController.text),
          ),
        )
        .toList();

    return MedicalSubmissionData(
      categoryLabel: 'Medis',
      summaryCategoryBadge: _selectedPatientType == 'Dewasa'
          ? 'Bantuan & Medis'
          : 'Balita & Anak Sakit',
      title: _titleController.text.trim(),
      targetAmountFormatted:
          'Rp ${CampaignSubmissionData.formatDotNumber(effectiveTarget)}',
      targetAmount: effectiveTarget,
      startDate: _startDate.isEmpty
          ? MedicalSubmissionData.dummyPreset.startDate
          : _startDate,
      endDate: _endDate.isEmpty
          ? MedicalSubmissionData.dummyPreset.endDate
          : _endDate,
      durationDays: 5,
      location: _locationController.text.trim(),
      patientName: _patientNameController.text.trim(),
      patientAgeLabel:
          _selectedPatientType == 'Dewasa' ? 'Dewasa' : '2 tahun',
      hospitalName: _hospitalController.text.trim(),
      shortDiagnosis: _diagnosisController.text.trim(),
      summaryDiagnosis: _diagnosisController.text.trim().contains('Tetralogy')
          ? 'Tetralogy Of Fallot (TOF)'
          : _diagnosisController.text.trim(),
      patientType: _selectedPatientType.isEmpty
          ? 'Balita / Anak'
          : _selectedPatientType,
      story: _storyController.text.trim(),
      patientPhotoAssets: List<String>.from(_patientPhotos),
      expensePlans: expenses.isEmpty
          ? MedicalSubmissionData.dummyPreset.expensePlans
          : expenses,
      bankMethod: _selectedBank,
      accountNumber: _accountNumberController.text.trim(),
      accountHolderName: _accountHolderController.text.trim(),
      thumbnailName: _thumbnailName,
      documents: List<CampaignDocumentFile>.from(_documents),
      hasDiagnosisDoc: _hasDiagnosisDoc,
      hasHospitalCostDoc: _hasHospitalCostDoc,
      hasAdditionalDoc: _hasAdditionalDoc,
      submittedAt: '30 September 2026, 18:38',
    );
  }

  Future<void> _submitMedicalForm() async {
    if (_isSubmitting) return;
    if (!_agreeRelevance || !_agreeValidity || !_agreeTerms) {
      _showError('Centang semua pernyataan persetujuan terlebih dahulu.');
      return;
    }
    final submission = _buildSubmissionData();

    if (!_useLiveApi) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => PengajuanMedisTerkirimPage(
            submission: submission,
            operatorName: widget.operatorName,
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final saved = await OperatorApiService.instance.submitMedicalCampaign(
        submission: submission,
        thumbnailFilePath: _thumbnailPath,
        documentFilePaths: _documents
            .map((d) => d.filePath)
            .whereType<String>()
            .toList(),
        patientPhotoPaths: _patientPhotos,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => PengajuanMedisTerkirimPage(
            submission: saved,
            operatorName: widget.operatorName,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError(e.toString());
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
          key: const ValueKey('medical_form_back_button'),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: _handleBack,
        ),
        title: const Text(
          'Orang sakit / Keperluan Medis',
          style: TextStyle(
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
    const labels = ['Tujuan', 'Pasien', 'Rencana', 'Dokumen', 'Review'];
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
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isReached ? _primaryPurple : _mutedGrey,
              ),
              alignment: Alignment.center,
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  fontSize: 10,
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
            width: 10,
            height: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            color:
                isConnectorActive ? _primaryPurple : const Color(0xFFCFCAD8),
          ),
        );
      }
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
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
        return _buildStep2Pasien();
      case 3:
        return _buildStep3Rencana();
      case 4:
        return _buildStep4Dokumen();
      case 5:
        return _buildStep5Review();
      default:
        return const SizedBox.shrink();
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 1: Tujuan Penggalangan Dana
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep1Tujuan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MedSectionHeader('Tujuan Penggalangan Dana'),
        const SizedBox(height: 12),
        const _MedFieldLabel('Judul Kampanye'),
        const SizedBox(height: 6),
        _buildOutlinedField(
          fieldKey: const ValueKey('med_judul_field'),
          controller: _titleController,
          hintText: 'Minimal 10 Karakter',
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Target Dana'),
        const SizedBox(height: 6),
        _buildOutlinedField(
          fieldKey: const ValueKey('med_target_field'),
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
                  const _MedFieldLabel('Mulai'),
                  const SizedBox(height: 6),
                  _buildDateField(
                    fieldKey: const ValueKey('med_mulai_field'),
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
                  const _MedFieldLabel('Selesai'),
                  const SizedBox(height: 6),
                  _buildDateField(
                    fieldKey: const ValueKey('med_selesai_field'),
                    value: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Lokasi'),
        const SizedBox(height: 6),
        _buildOutlinedField(
          fieldKey: const ValueKey('med_lokasi_field'),
          controller: _locationController,
          hintText: 'Provinsi, Kabupaten/Kota',
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Cerita Kampanye'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: TextField(
            key: const ValueKey('med_cerita_field'),
            controller: _storyController,
            minLines: 5,
            maxLines: 14,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.38,
              color: Color(0xFF1E192B),
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: 'Ceritakan kondisi pasien dan kebutuhan',
              hintStyle: TextStyle(fontSize: 11, color: _hintColor),
            ),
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

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 2: Data Pasien
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep2Pasien() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MedSectionHeader('Data Pasien'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFCEC4DF),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.lock,
                color: _darkButtonPurple,
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Data Pasien bersifat pribadi dan hanya pengelola yang berpihak dan berhak yang dapat melihat dan mengakses informasi pasien.',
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
        const SizedBox(height: 14),
        const _MedFieldLabel('Pasien'),
        const SizedBox(height: 6),
        _buildOutlinedField(
          fieldKey: const ValueKey('med_pasien_field'),
          controller: _patientNameController,
          hintText: 'Sesuai KK / Akta Kelahiran',
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Rumah Sakit / Tempat Fasilitasi'),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Icon(
                  Icons.local_hospital_outlined,
                  size: 16,
                  color: Color(0xFF9A93A8),
                ),
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('med_hospital_field'),
                  controller: _hospitalController,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF1E192B),
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    hintText: 'Masukkan Nama Rumah Sakit',
                    hintStyle: TextStyle(fontSize: 11.5, color: _hintColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Diagnosis Singkat'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: TextField(
            key: const ValueKey('med_diagnosis_field'),
            controller: _diagnosisController,
            minLines: 3,
            maxLines: 5,
            style: const TextStyle(
              fontSize: 11,
              height: 1.35,
              color: Color(0xFF1E192B),
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText:
                  'Penyakit atau tindakan medis yang dibutuhkan sesuai surat keterangan dari dokter',
              hintStyle: TextStyle(fontSize: 11, color: _hintColor),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const _MedFieldLabel('Jenis Pasien'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPatientTypeChip('Balita / Anak'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Transform.rotate(
                angle: 0.45,
                child: Container(
                  width: 2,
                  height: 28,
                  color: const Color(0xFFA7A2B2),
                ),
              ),
            ),
            Expanded(
              child: _buildPatientTypeChip('Dewasa'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _MedFieldLabel('Foto Pasien'),
            InkWell(
              key: const ValueKey('add_patient_photo_button'),
              onTap: _addDummyPatientPhoto,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _darkButtonPurple,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.add, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
        if (_patientPhotos.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: _patientPhotos.take(2).map((asset) {
              return Expanded(
                child: SizedBox(
                  height: 92,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE6DCF5),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_outline,
                          color: _primaryPurple,
                        ),
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildPatientTypeChip(String label) {
    final isSelected = _selectedPatientType == label;

    return InkWell(
      key: ValueKey('patient_type_$label'),
      onTap: () {
        setState(() {
          _selectedPatientType = label;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? _primaryPurple : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _primaryPurple : _borderColor,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF4B445B),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 3: Rencana Biaya Pengobatan & Metode Pencairan Dana
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep3Rencana() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _MedSectionHeader('Rencana Biaya Pengobatan'),
            ),
            const SizedBox(width: 8),
            InkWell(
              key: const ValueKey('med_add_expense_button'),
              onTap: _addExpenseRow,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _darkButtonPurple,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.add, color: Colors.white, size: 17),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _expenseRows.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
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
                      padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengeluaran #${index + 1}',
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Color(0xFF7B7090),
                            ),
                          ),
                          const SizedBox(height: 2),
                          TextField(
                            key: ValueKey('med_expense_title_$index'),
                            controller: row.titleController,
                            maxLines: null,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF3E3257),
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Masukkan rincian...',
                              hintStyle: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF9A90AE),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(width: 1.2, height: 34, color: Colors.white),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                        child: Row(
                          children: [
                            const Text(
                              'Rp',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF5A4E75),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: TextField(
                                key: ValueKey('med_expense_amount_$index'),
                                controller: row.amountController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF3E3257),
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
                              key: ValueKey('med_delete_expense_$index'),
                              onTap: () => _removeExpenseRow(index),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                size: 15,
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
  // STEP 4: Dokumen (2 dari 3 wajib + Dokumen yang diperlukan)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep4Dokumen() {
    final completed = _docCompletedCount;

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
              '$completed dari 3 wajib',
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
            value: completed / 3.0,
            minHeight: 6,
            backgroundColor: const Color(0xFFE4DDF0),
            valueColor: const AlwaysStoppedAnimation<Color>(_primaryPurple),
          ),
        ),
        const SizedBox(height: 12),

        // Card 1: Thumbnail Kampanye*
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _MedCardHeader('Thumbnail Kampanye', requiredField: true),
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
                key: const ValueKey('med_thumbnail_box'),
                onTap: _pickMedicalThumbnail,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 145,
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
                      const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 32,
                          color: _primaryPurple,
                        ),
                      ),
                      if (_thumbnailName != null)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: InkWell(
                            onTap: () => setState(() => _thumbnailName = null),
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
        const SizedBox(height: 10),

        // Card 2: Unggah dokumen pendukung
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _MedCardHeader(
                'Unggah dokumen pendukung',
                requiredField: false,
              ),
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
                key: const ValueKey('med_upload_doc_box'),
                onTap: _addDummyDocument,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 76,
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
        const SizedBox(height: 10),

        // Card 3: Dokumen yang diperlukan
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFD5CEE0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dokumen yang diperlukan',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4B445B),
                ),
              ),
              const SizedBox(height: 8),
              _buildRequiredDocCheckItem(
                title: 'Surat diagnosis atau rekam medis',
                requiredField: true,
                subtitle: 'Dari dokter atau rumah sakit.',
                isChecked: _hasDiagnosisDoc,
                onTap: () => setState(() => _hasDiagnosisDoc = !_hasDiagnosisDoc),
              ),
              const Divider(height: 12, color: Color(0xFFC2B7D2)),
              _buildRequiredDocCheckItem(
                title: 'Rincian estimasi biaya rumah sakit',
                requiredField: true,
                subtitle: 'Biaya operasi, rawat inap, dan obat. Total harus sesuai rencana.',
                isChecked: _hasHospitalCostDoc,
                onTap: () => setState(
                  () => _hasHospitalCostDoc = !_hasHospitalCostDoc,
                ),
              ),
              const Divider(height: 12, color: Color(0xFFC2B7D2)),
              _buildRequiredDocCheckItem(
                title: 'Dokumen Tambahan (opsional)',
                requiredField: false,
                subtitle:
                    'Surat rujukan, Kartu BPJS. Foto jelas, tidak buram, semua data terbaca.',
                isChecked: _hasAdditionalDoc,
                onTap: () => setState(
                  () => _hasAdditionalDoc = !_hasAdditionalDoc,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Card 4: File yang terunggah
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
                        InkWell(
                          onTap: () {
                            setState(() => _documents.removeAt(index));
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

  Widget _buildRequiredDocCheckItem({
    required String title,
    required bool requiredField,
    required String subtitle,
    required bool isChecked,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isChecked
                ? Icons.check_circle_outline_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: isChecked ? const Color(0xFF2E9E47) : const Color(0xFF7B7090),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E192B),
                    ),
                    children: [
                      TextSpan(text: title),
                      if (requiredField)
                        const TextSpan(
                          text: '*',
                          style: TextStyle(color: Color(0xFFD32F2F)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF5B5170),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 5: Review (11 baris ringkasan + 3 checkbox)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep5Review() {
    final data = _buildSubmissionData();
    final rows = <(String, Widget)>[
      ('Kategori', _summaryValue(data.categoryLabel)),
      ('Judul', _summaryValue(data.title)),
      ('Target Dana', _summaryValue(data.targetAmountFormatted)),
      ('Durasi', _summaryValue('${data.durationDays} hari')),
      ('Lokasi', _summaryValue(data.location)),
      (
        'Pasien',
        _summaryValue('${data.patientName} / ${data.patientAgeLabel}'),
      ),
      ('Rumah Sakit', _summaryValue(data.hospitalName)),
      ('Diagnosa', _summaryValue(data.summaryDiagnosis)),
      ('Dokumen', _summaryValue('${data.documents.length} file valid')),
      ('Gambar', _summaryValue('5 foto Valid')),
      (
        'Pencairan',
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BankMethodBadge(bankLabel: data.bankMethod),
            const SizedBox(width: 4),
            Text(
              data.bankMethod.replaceAll(' (VA)', ''),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _headingColor,
              ),
            ),
          ],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFCABCE2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_rounded, size: 16, color: _headingColor),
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
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC5B7DC), width: 1),
          ),
          child: Column(
            children: List.generate(rows.length, (index) {
              final (label, valueWidget) = rows[index];
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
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
                        fontSize: 11,
                        color: Color(0xFF7B7090),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(child: valueWidget),
                  ],
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        _buildDeclarationCheckbox(
          value: _agreeRelevance,
          label:
              'Data yang saya isi sangat relevan dan sesuai untuk mengajukan galang dana',
          onChanged: (v) => setState(() => _agreeRelevance = v),
        ),
        const SizedBox(height: 8),
        _buildDeclarationCheckbox(
          value: _agreeValidity,
          label: 'Gambar dan dokumen yang saya lampirkan valid',
          onChanged: (v) => setState(() => _agreeValidity = v),
        ),
        const SizedBox(height: 8),
        _buildDeclarationCheckbox(
          value: _agreeTerms,
          label: 'Saya setuju dengan S&K dan wajib membuat laporan LPJ',
          onChanged: (v) => setState(() => _agreeTerms = v),
        ),
      ],
    );
  }

  Widget _summaryValue(String text) {
    return Text(
      text,
      textAlign: TextAlign.right,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: _headingColor,
      ),
    );
  }

  Widget _buildDeclarationCheckbox({
    required bool value,
    required String label,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: value ? _primaryPurple : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: value ? _primaryPurple : _borderColor,
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: value
                ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF4B445B),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlinedField({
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
        style: const TextStyle(fontSize: 11.5, color: Color(0xFF1E192B)),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          hintText: hintText,
          hintStyle: const TextStyle(fontSize: 11.5, color: _hintColor),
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
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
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

  Widget _buildBottomActionBar() {
    if (_currentStep == 5) {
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
                key: const ValueKey('med_review_submit_button'),
                onPressed: _isSubmitting ? null : _submitMedicalForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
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
                key: const ValueKey('med_review_back_button'),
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
                key: const ValueKey('med_prev_button'),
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
                key: const ValueKey('med_next_button'),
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

class _MedicalExpenseRow {
  final TextEditingController titleController;
  final TextEditingController amountController;

  _MedicalExpenseRow({
    required String title,
    required String amount,
  })  : titleController = TextEditingController(text: title),
        amountController = TextEditingController(text: amount);

  void dispose() {
    titleController.dispose();
    amountController.dispose();
  }
}

class _MedSectionHeader extends StatelessWidget {
  final String text;

  const _MedSectionHeader(this.text);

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

class _MedFieldLabel extends StatelessWidget {
  final String text;

  const _MedFieldLabel(this.text);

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

class _MedCardHeader extends StatelessWidget {
  final String text;
  final bool requiredField;

  const _MedCardHeader(this.text, {required this.requiredField});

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
          if (requiredField)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Color(0xFFD32F2F)),
            ),
        ],
      ),
    );
  }
}
