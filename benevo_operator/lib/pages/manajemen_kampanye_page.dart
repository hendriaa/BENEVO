import 'dart:io' show Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/campaign_management_item.dart';
import '../services/operator_api_service.dart';
import '../utils/operator_navigation.dart';
import '../widgets/campaign_management_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_filter_dropdown.dart';
import '../widgets/operator_top_app_bar.dart';
import 'detail_kampanye_page.dart';
import 'pencairan_dana_page.dart';
import 'pengajuan_galang_dana_page.dart';

class ManajemenKampanyePage extends StatefulWidget {
  final String? operatorName;
  final OperatorApiService? apiService;

  const ManajemenKampanyePage({
    super.key,
    this.operatorName,
    this.apiService,
  });

  @override
  State<ManajemenKampanyePage> createState() => _ManajemenKampanyePageState();
}

class _ManajemenKampanyePageState extends State<ManajemenKampanyePage> {
  late final OperatorApiService _apiService;
  String? _selectedCategory;
  CampaignStatusType? _selectedStatus;

  List<CampaignManagementItem> _allCampaigns = const [];
  List<String> _categoryOptions = OperatorDummyData.campaignCategories;
  bool _isLoading = false;
  String? _errorMessage;

  bool get _useLiveApi {
    if (widget.apiService != null) return true;
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? OperatorApiService.instance;
    if (!_useLiveApi) {
      _allCampaigns = OperatorDummyData.managedCampaigns;
    }

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    if (_useLiveApi) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        _apiService.fetchCampaigns(),
        _apiService.fetchCategories(),
      ]);
      if (!mounted) return;
      final campaigns = results[0] as List<CampaignManagementItem>;
      final categories = results[1] as List<OperatorCategoryItem>;
      setState(() {
        _allCampaigns = campaigns;
        if (categories.isNotEmpty) {
          _categoryOptions = categories.map((c) => c.categoryName).toList();
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  List<CampaignManagementItem> get _filteredCampaigns {
    return _allCampaigns.where((item) {
      final matchesCategory = _selectedCategory == null ||
          _normalizeCategory(item.category) ==
              _normalizeCategory(_selectedCategory!);
      final matchesStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      return matchesCategory && matchesStatus;
    }).toList();
  }

  String _normalizeCategory(String raw) {
    return raw
        .toLowerCase()
        .replaceAll(' & ', ' ')
        .replaceAll(' dan ', ' ')
        .trim();
  }

  void _onBottomNavTap(int index) {
    navigateOperatorTab(
      context,
      currentIndex: 1,
      targetIndex: index,
      operatorName: widget.operatorName,
    );
  }

  Future<void> _openPengajuanGalangDana() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PengajuanGalangDanaPage(
          operatorName: widget.operatorName,
        ),
      ),
    );
    if (_useLiveApi && mounted) {
      _loadData();
    }
  }

  Future<void> _openCampaignDetail(CampaignManagementItem campaign) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailKampanyePage(
          campaign: campaign,
          apiService: widget.apiService,
        ),
      ),
    );
    if (_useLiveApi && mounted) {
      _loadData();
    }
  }

  Future<void> _openDisbursePage(CampaignManagementItem campaign) async {
    if (!_useLiveApi) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pencairan dana untuk ${campaign.title} (Preview UI)',
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PencairanDanaPage(
          campaign: campaign,
          apiService: widget.apiService,
        ),
      ),
    );
    if (_useLiveApi && mounted) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final campaigns = _filteredCampaigns;

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          OperatorTopAppBar(
            title: 'Manajemen Kampanye',
            operatorName: AuthSession.instance.userName ??
                widget.operatorName ??
                'Operator Benevo',
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _useLiveApi ? _loadData : () async {},
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        key: const ValueKey('create_campaign_button'),
                        onPressed: _openPengajuanGalangDana,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          '+ Buat Kampanye',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OperatorFilterDropdown(
                          key: const ValueKey('kategori_filter_dropdown'),
                          placeholder: 'Kategori',
                          selectedValue: _selectedCategory,
                          options: _categoryOptions,
                          menuWidth: 190,
                          fontSize: 11,
                          onSelected: (value) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          },
                        ),
                        const SizedBox(width: 14),
                        OperatorFilterDropdown(
                          key: const ValueKey('status_filter_dropdown'),
                          placeholder: 'Status',
                          selectedValue: _selectedStatus?.label,
                          options: OperatorDummyData.campaignStatuses
                              .map((s) => s.label)
                              .toList(),
                          menuWidth: 140,
                          onSelected: (value) {
                            setState(() {
                              if (value == null) {
                                _selectedStatus = null;
                              } else {
                                _selectedStatus = OperatorDummyData
                                    .campaignStatuses
                                    .firstWhere((s) => s.label == value);
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${campaigns.length} Kampanye',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_isLoading && _allCampaigns.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (_errorMessage != null && _allCampaigns.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _loadData,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      )
                    else if (campaigns.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Tidak ada kampanye yang sesuai dengan filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: campaigns.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final campaign = campaigns[index];
                          return CampaignManagementCard(
                            campaign: campaign,
                            onTap: () => _openCampaignDetail(campaign),
                            onDisburseTap: () => _openDisbursePage(campaign),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 1,
        onTap: _onBottomNavTap,
      ),
    );
  }
}
