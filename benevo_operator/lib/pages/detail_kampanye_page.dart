import 'dart:io' show Platform;
import 'package:benevo_mobile/core/config/api_config.dart';
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../models/campaign_management_item.dart';
import '../models/operator_dashboard_data.dart';
import '../services/operator_api_service.dart';
import '../widgets/benevo_logo.dart';
import 'pencairan_dana_page.dart';

class DetailKampanyePage extends StatefulWidget {
  final CampaignManagementItem campaign;
  final OperatorApiService? apiService;

  const DetailKampanyePage({
    super.key,
    required this.campaign,
    this.apiService,
  });

  @override
  State<DetailKampanyePage> createState() => _DetailKampanyePageState();
}

class _DetailKampanyePageState extends State<DetailKampanyePage> {
  late CampaignManagementItem _campaign;
  late final OperatorApiService _apiService;
  late final TextEditingController _descriptionController;
  bool _isEditingDescription = false;
  bool _hasEditedDescription = false;
  bool _isEditingDates = false;
  bool _isSaving = false;
  late String _startDate;
  late String _endDate;

  bool get _useLiveApi {
    if (widget.apiService != null) return true;
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    _campaign = widget.campaign;
    _apiService = widget.apiService ?? OperatorApiService.instance;
    _descriptionController = TextEditingController(
      text: _campaign.description,
    );
    _startDate = _campaign.startDate;
    _endDate = _campaign.endDate;

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    if (_useLiveApi && _campaign.id > 0) {
      _refreshDetail();
    }
  }

  Future<void> _refreshDetail() async {
    try {
      final latest = await _apiService.fetchCampaignDetail(_campaign.id);
      if (!mounted) return;
      setState(() {
        _campaign = latest;
        if (!_isEditingDescription && !_hasEditedDescription) {
          _descriptionController.text = latest.description;
        }
        if (!_isEditingDates) {
          _startDate = latest.startDate;
          _endDate = latest.endDate;
        }
      });
    } catch (_) {
      // Pertahankan data awal jika refresh gagal
    }
  }

  Future<void> _saveChanges() async {
    if (!_useLiveApi || _campaign.id <= 0 || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final updated = await _apiService.updateCampaignDetail(
        _campaign.id,
        description: _descriptionController.text.trim(),
        startDateIso: _toIsoDate(_startDate),
        endDateIso: _toIsoDate(_endDate),
      );
      if (!mounted) return;
      setState(() {
        _campaign = updated;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan detail kampanye berhasil disimpan.'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _toIsoDate(String ddmmyyyy) {
    final parts = ddmmyyyy.split('/');
    if (parts.length == 3) {
      return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    }
    return ddmmyyyy;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = _parseDate(isStart ? _startDate : _endDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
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
    if (_useLiveApi) {
      await _saveChanges();
    }
  }

  DateTime _parseDate(String raw) {
    final parts = raw.split('/');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]) ?? 1;
      final month = int.tryParse(parts[1]) ?? 1;
      final year = int.tryParse(parts[2]) ?? 2026;
      return DateTime(year, month, day);
    }
    return DateTime(2026, 10, 1);
  }

  @override
  Widget build(BuildContext context) {
    final campaign = _campaign;
    final counterText =
        (!_hasEditedDescription && campaign.initialCounterLabel != null)
            ? campaign.initialCounterLabel!
            : '${_descriptionController.text.length}/1000';

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _buildTopAppBar(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _FieldLabel('Judul Kampanye'),
                  const SizedBox(height: 6),
                  _ReadOnlyGreyBox(text: campaign.title),
                  const SizedBox(height: 14),
                  const _FieldLabel('Thumbnail Kampanye'),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 165,
                    width: double.infinity,
                    child: _buildThumbnailImage(campaign.thumbnailAsset),
                  ),
                  const SizedBox(height: 14),
                  const _FieldLabel('Kategori Kampanye'),
                  const SizedBox(height: 6),
                  _ReadOnlyGreyBox(text: campaign.category),
                  const SizedBox(height: 12),
                  const _FieldLabel('Lokasi'),
                  const SizedBox(height: 6),
                  _ReadOnlyGreyBox(text: campaign.location),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const _FieldLabel('Deskripsi'),
                      const SizedBox(width: 6),
                      InkWell(
                        key: const ValueKey('edit_description_icon'),
                        onTap: () {
                          final wasEditing = _isEditingDescription;
                          setState(() {
                            _isEditingDescription = !_isEditingDescription;
                          });
                          if (wasEditing && _hasEditedDescription && _useLiveApi) {
                            _saveChanges();
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Icon(
                            Icons.edit,
                            size: 14,
                            color: _isEditingDescription
                                ? AppColors.primaryIndigo
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFDFDF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _isEditingDescription
                            ? TextField(
                                controller: _descriptionController,
                                maxLines: null,
                                maxLength: 1000,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.38,
                                  color: Color(0xFF2B2B2B),
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  counterText: '',
                                ),
                                onChanged: (_) {
                                  setState(() {
                                    _hasEditedDescription = true;
                                  });
                                },
                              )
                            : Text(
                                _descriptionController.text,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.38,
                                  color: Color(0xFF2B2B2B),
                                ),
                              ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            counterText,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF6B6B6B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _FieldLabel('Jumlah Target Donasi'),
                  const SizedBox(height: 6),
                  _ReadOnlyGreyBox(
                    text:
                        'Rp ${OperatorDashboardData.formatDotNumber(campaign.targetAmount)}',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const _FieldLabel('Tanggal Penggalangan Dana'),
                      const SizedBox(width: 6),
                      InkWell(
                        key: const ValueKey('edit_dates_icon'),
                        onTap: () {
                          setState(() {
                            _isEditingDates = !_isEditingDates;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Icon(
                            Icons.edit,
                            size: 14,
                            color: _isEditingDates
                                ? AppColors.primaryIndigo
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _DateFieldBox(
                          label: 'Mulai',
                          value: _startDate,
                          onTap: () => _pickDate(isStart: true),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _DateFieldBox(
                          label: 'Berakhir',
                          value: _endDate,
                          onTap: () => _pickDate(isStart: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Builder(
                    builder: (context) {
                      final bool isEligible = _useLiveApi
                          ? campaign.canDisburse
                          : (campaign.progressPercent >= 100 ||
                              (campaign.targetAmount > 0 &&
                                  campaign.collectedAmount >=
                                      campaign.targetAmount));

                      return SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          key: const ValueKey('ajukan_pencairan_button'),
                          onPressed: isEligible
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PencairanDanaPage(
                                        campaign: campaign,
                                        apiService: widget.apiService,
                                      ),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF422183),
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor: const Color(0xFFBDBDBD),
                            disabledForegroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Ajukan Pencairan Dana',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      key: const ValueKey('tutup_detail_button'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C7FD8),
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildThumbnailImage(String path) {
    final fallback = Container(
      color: const Color(0xFFE0E0E0),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.textSecondary,
        size: 36,
      ),
    );

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(path, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
    }
    if (path.startsWith('/storage/')) {
      final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api$'), '');
      return Image.network('$base$path', fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
    }
    return Image.asset(path, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
  }

  Widget _buildTopAppBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFECEAF2),
            width: 1,
          ),
        ),
      ),
      child: const Row(
        children: [
          BenevoLogo(
            size: 30,
            borderRadius: 8,
            showShadow: false,
            transparentBackground: false,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Detail Kampanye',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryIndigo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryIndigo,
      ),
    );
  }
}

class _ReadOnlyGreyBox extends StatelessWidget {
  final String text;

  const _ReadOnlyGreyBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFDFDFDF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF8C8C8C),
        ),
      ),
    );
  }
}

class _DateFieldBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateFieldBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFDFDFDF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2B2B2B),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.primaryIndigo,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
