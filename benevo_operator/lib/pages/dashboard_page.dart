import 'dart:io' show Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/operator_dashboard_data.dart';
import '../services/operator_api_service.dart';
import '../utils/operator_navigation.dart';
import '../widgets/campaign_activity_chart.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/my_campaign_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_top_app_bar.dart';

class DashboardPage extends StatefulWidget {
  final String? operatorName;
  final OperatorApiService? apiService;

  const DashboardPage({
    super.key,
    this.operatorName,
    this.apiService,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late OperatorDashboardData _dashboardData;
  late final OperatorApiService _apiService;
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
    _dashboardData = _useLiveApi
        ? OperatorDashboardData(
            operatorName: AuthSession.instance.userName ??
                widget.operatorName ??
                'Operator Benevo',
            operatorEmail: AuthSession.instance.userEmail ?? '',
            activeCampaignsCount: 0,
            totalCollectedAmount: 0,
            unreadNotificationsCount: 0,
            weeklyActivity: const [],
            myCampaigns: const [],
          )
        : OperatorDummyData.dashboard(operatorName: widget.operatorName);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    if (_useLiveApi) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiService.fetchDashboard();
      if (!mounted) return;
      setState(() {
        _dashboardData = data;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          OperatorTopAppBar(
            title: 'Dashboard',
            operatorName: _dashboardData.operatorName,
            unreadNotificationsCount: _dashboardData.unreadNotificationsCount,
          ),
          Expanded(
            child: _buildDashboardTab(),
          ),
        ],
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 0,
        onTap: (index) => navigateOperatorTab(
          context,
          currentIndex: 0,
          targetIndex: index,
          operatorName: _dashboardData.operatorName,
        ),
      ),
    );
  }

  void _showCampaignDetailSheet(OperatorCampaignItem campaign) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                campaign.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Terkumpul Rp ${OperatorDashboardData.formatDotNumber(campaign.collectedAmount)} '
                'dari target Rp ${OperatorDashboardData.formatDotNumber(campaign.targetAmount)} '
                '(${campaign.progressPercent}%)',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sisa waktu: ${campaign.remainingDays} hari • Status: ${campaign.status}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.primaryIndigo,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboardTab() {
    if (_isLoading && _dashboardData.myCampaigns.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _useLiveApi ? _loadDashboard : () async {},
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadDashboard,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              children: [
                Expanded(
                  child: DashboardStatCard(
                    title: 'Kampanye Aktif',
                    value: '${_dashboardData.activeCampaignsCount}',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: DashboardStatCard(
                    title: 'Dana Terkumpul',
                    value: OperatorDashboardData.formatDotNumber(
                      _dashboardData.totalCollectedAmount,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CampaignActivityChart(activities: _dashboardData.weeklyActivity),
            const SizedBox(height: 16),
            MyCampaignCard(
              campaigns: _dashboardData.myCampaigns,
              onCampaignTap: _showCampaignDetailSheet,
            ),
          ],
        ),
      ),
    );
  }
}
