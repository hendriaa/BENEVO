import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/operator_dashboard_data.dart';
import '../utils/operator_navigation.dart';
import '../widgets/campaign_activity_chart.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/my_campaign_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_top_app_bar.dart';

class DashboardPage extends StatefulWidget {
  final String? operatorName;

  const DashboardPage({
    super.key,
    this.operatorName,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late OperatorDashboardData _dashboardData;

  @override
  void initState() {
    super.initState();
    _dashboardData = OperatorDummyData.dashboard(
      operatorName: widget.operatorName,
    );

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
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
          operatorName: widget.operatorName,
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
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
    );
  }
}
