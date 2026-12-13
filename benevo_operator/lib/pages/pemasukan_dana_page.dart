import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/fund_income_item.dart';
import '../models/operator_dashboard_data.dart';
import '../services/operator_api_service.dart';
import '../utils/operator_navigation.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_filter_dropdown.dart';
import '../widgets/operator_top_app_bar.dart';

class PemasukanDanaPage extends StatefulWidget {
  final String? operatorName;
  final OperatorApiService? apiService;

  const PemasukanDanaPage({
    super.key,
    this.operatorName,
    this.apiService,
  });

  @override
  State<PemasukanDanaPage> createState() => _PemasukanDanaPageState();
}

class _PemasukanDanaPageState extends State<PemasukanDanaPage> {
  static const int _pageSize = 10;

  late final OperatorApiService _apiService;
  String? _selectedCampaign;
  String? _selectedMethod;
  bool? _selectedSuccessStatus;
  int _currentPage = 1;

  List<FundIncomeItem> _liveRows = const [];
  List<String> _campaignOptions = OperatorDummyData.incomeCampaignOptions;
  List<String> _methodOptions = OperatorDummyData.paymentMethodOptions;
  int _liveSuccessCount = 0;
  int _liveFailedCount = 0;
  int _liveTotalPages = 1;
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
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    if (_useLiveApi) {
      _loadIncomes();
    }
  }

  Future<void> _loadIncomes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await _apiService.fetchIncomes(
        campaignTitle: _selectedCampaign,
        paymentMethod: _selectedMethod,
        isSuccess: _selectedSuccessStatus,
        page: _currentPage,
        perPage: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _liveRows = result.items;
        _liveSuccessCount = result.successCount;
        _liveFailedCount = result.failedCount;
        _liveTotalPages = math.max(1, result.lastPage);
        _currentPage = result.currentPage;
        if (result.campaignOptions.isNotEmpty) {
          _campaignOptions = result.campaignOptions;
        }
        if (result.paymentMethodOptions.isNotEmpty) {
          _methodOptions = result.paymentMethodOptions;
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

  List<FundIncomeItem> get _filteredByCampaignAndMethod {
    return OperatorDummyData.fundIncomes.where((item) {
      final matchesCampaign = _selectedCampaign == null ||
          item.campaignFilterKey.toLowerCase() ==
              _selectedCampaign!.toLowerCase();
      final matchesMethod = _selectedMethod == null ||
          item.paymentMethod.toLowerCase() == _selectedMethod!.toLowerCase();
      return matchesCampaign && matchesMethod;
    }).toList();
  }

  List<FundIncomeItem> get _filteredIncomes {
    return _filteredByCampaignAndMethod.where((item) {
      return _selectedSuccessStatus == null ||
          item.isSuccess == _selectedSuccessStatus;
    }).toList();
  }

  void _onBottomNavTap(int index) {
    navigateOperatorTab(
      context,
      currentIndex: 2,
      targetIndex: index,
      operatorName: widget.operatorName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int successCount;
    final int failedCount;
    final int totalPages;
    final int safePage;
    final List<FundIncomeItem> visibleRows;

    if (_useLiveApi) {
      successCount = _liveSuccessCount;
      failedCount = _liveFailedCount;
      totalPages = _liveTotalPages;
      safePage = _currentPage.clamp(1, totalPages);
      visibleRows = _liveRows;
    } else {
      final baseFiltered = _filteredByCampaignAndMethod;
      final filtered = _filteredIncomes;
      successCount = baseFiltered.where((item) => item.isSuccess).length;
      failedCount = baseFiltered.where((item) => !item.isSuccess).length;
      totalPages = math.max(1, (filtered.length / _pageSize).ceil());
      safePage = _currentPage.clamp(1, totalPages);
      final startIndex = (safePage - 1) * _pageSize;
      final endIndex = math.min(startIndex + _pageSize, filtered.length);
      visibleRows = filtered.sublist(startIndex, endIndex);
    }

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          OperatorTopAppBar(
            title: 'Pemasukan Dana',
            operatorName: AuthSession.instance.userName ??
                widget.operatorName ??
                'Operator Benevo',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSuccessStatus =
                                _selectedSuccessStatus == true ? null : true;
                            _currentPage = 1;
                          });
                          if (_useLiveApi) _loadIncomes();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: _selectedSuccessStatus == true
                                ? Border.all(
                                    color: AppColors.primaryIndigo,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: DashboardStatCard(
                            title: 'Berhasil',
                            value: '$successCount',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSuccessStatus =
                                _selectedSuccessStatus == false ? null : false;
                            _currentPage = 1;
                          });
                          if (_useLiveApi) _loadIncomes();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: _selectedSuccessStatus == false
                                ? Border.all(
                                    color: AppColors.primaryIndigo,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: DashboardStatCard(
                            title: 'Gagal',
                            value: '$failedCount',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: OperatorFilterDropdown(
                        key: const ValueKey('income_campaign_dropdown'),
                        placeholder: 'Kampanye',
                        selectedValue: _selectedCampaign,
                        options: _campaignOptions,
                        menuWidth: 200,
                        fontSize: 11,
                        expandContent: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        onSelected: (value) {
                          setState(() {
                            _selectedCampaign = value;
                            _currentPage = 1;
                          });
                          if (_useLiveApi) _loadIncomes();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: OperatorFilterDropdown(
                        key: const ValueKey('income_method_dropdown'),
                        placeholder: 'Metode Pembayaran',
                        selectedValue: _selectedMethod,
                        options: _methodOptions,
                        menuWidth: 175,
                        fontSize: 11,
                        expandContent: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        onSelected: (value) {
                          setState(() {
                            _selectedMethod = value;
                            _currentPage = 1;
                          });
                          if (_useLiveApi) _loadIncomes();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    _PaginationButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: safePage > 1
                          ? () {
                              setState(() {
                                _currentPage = safePage - 1;
                              });
                              if (_useLiveApi) _loadIncomes();
                            }
                          : null,
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFDFDAE8),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '$safePage',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _PaginationButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: safePage < totalPages
                          ? () {
                              setState(() {
                                _currentPage = safePage + 1;
                              });
                              if (_useLiveApi) _loadIncomes();
                            }
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: _isLoading && visibleRows.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : _errorMessage != null && visibleRows.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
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
                                onPressed: _loadIncomes,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _useLiveApi ? _loadIncomes : () async {},
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            child: _FundIncomeTable(rows: visibleRows),
                          ),
                        ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 2,
        onTap: _onBottomNavTap,
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _PaginationButton({
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Color(0xFFDFDAE8),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap != null
              ? AppColors.textPrimary
              : AppColors.textSecondary.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _FundIncomeTable extends StatelessWidget {
  final List<FundIncomeItem> rows;

  const _FundIncomeTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFE6E1F0),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              color: const Color(0xFFD5C7EC),
              child: const IntrinsicHeight(
                child: Row(
                  children: [
                    _HeaderCell(text: 'Nominal', flex: 19),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Donatur', flex: 15),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Kampanye', flex: 28),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Metode\nPembayaran', flex: 20),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Status', flex: 18),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Tidak ada data pemasukan dana sesuai filter.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ...List.generate(rows.length, (index) {
                final item = rows[index];
                final rowColor = index.isOdd
                    ? const Color(0xFFF3F1F7)
                    : AppColors.white;

                return Container(
                  decoration: BoxDecoration(
                    color: rowColor,
                    border: index < rows.length - 1
                        ? const Border(
                            bottom: BorderSide(
                              color: Color(0xFFEAE6F2),
                              width: 1,
                            ),
                          )
                        : null,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BodyCell(
                          flex: 19,
                          text:
                              'Rp${OperatorDashboardData.formatDotNumber(item.nominal)}',
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 15,
                          text: item.donorName,
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 28,
                          text: item.campaignTitle,
                          fontSize: 8.5,
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 20,
                          text: item.paymentMethod,
                        ),
                        const _BodyDivider(),
                        Expanded(
                          flex: 18,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 8,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: item.isSuccess
                                      ? const Color(0xFFC8F7CE)
                                      : const Color(0xFFFCD2D2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.statusLabel,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w600,
                                    color: item.isSuccess
                                        ? const Color(0xFF2E8B45)
                                        : const Color(0xFFC93B3B),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell({
    required this.text,
    required this.flex,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  final int flex;
  final String text;
  final double fontSize;

  const _BodyCell({
    required this.flex,
    required this.text,
    this.fontSize = 9.0,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF4B4656),
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderDivider extends StatelessWidget {
  const _HeaderDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      color: const Color(0xFFC4B4E0),
    );
  }
}

class _BodyDivider extends StatelessWidget {
  const _BodyDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      color: const Color(0xFFEAE6F2),
    );
  }
}
