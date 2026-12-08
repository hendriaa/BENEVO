import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/operator_dashboard_data.dart';
import '../utils/operator_navigation.dart';
import '../widgets/benevo_logo.dart';
import '../widgets/campaign_activity_chart.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/my_campaign_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import 'login_page.dart';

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

  void _handleLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  void _showNotificationsSheet() {
    final unread = _dashboardData.unreadNotificationsCount;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifikasi Operator',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryIndigo,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Anda memiliki $unread notifikasi terbaru pada kampanye aktif.',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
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

  void _showProfileSheet() {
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
              Row(
                children: [
                  const BenevoLogo(size: 42, borderRadius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dashboardData.operatorName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _dashboardData.operatorEmail,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navActiveCircle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Operator',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryIndigo,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  key: const ValueKey('operator_logout_button'),
                  onPressed: () {
                    Navigator.pop(context);
                    _handleLogout();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text(
                    'Keluar',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          _buildTopAppBar(context),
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

  Widget _buildTopAppBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final hasUnread = _dashboardData.unreadNotificationsCount > 0;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const BenevoLogo(
            size: 30,
            borderRadius: 8,
            showShadow: false,
            transparentBackground: false,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryIndigo,
              ),
            ),
          ),
          InkWell(
            key: const ValueKey('operator_notification_button'),
            onTap: _showNotificationsSheet,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 24,
                    color: AppColors.textPrimary,
                  ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: hasUnread
                            ? AppColors.error
                            : const Color(0xFF9C27B0),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            key: const ValueKey('operator_profile_button'),
            onTap: _showProfileSheet,
            borderRadius: BorderRadius.circular(20),
            child: const Icon(
              Icons.account_circle,
              size: 30,
              color: AppColors.primaryIndigo,
            ),
          ),
        ],
      ),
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
