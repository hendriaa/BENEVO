import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/campaign_management_item.dart';
import '../utils/operator_navigation.dart';
import '../widgets/campaign_management_card.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_filter_dropdown.dart';
import '../widgets/operator_top_app_bar.dart';
import 'detail_kampanye_page.dart';

class ManajemenKampanyePage extends StatefulWidget {
  final String? operatorName;

  const ManajemenKampanyePage({
    super.key,
    this.operatorName,
  });

  @override
  State<ManajemenKampanyePage> createState() => _ManajemenKampanyePageState();
}

class _ManajemenKampanyePageState extends State<ManajemenKampanyePage> {
  String? _selectedCategory;
  CampaignStatusType? _selectedStatus;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  List<CampaignManagementItem> get _filteredCampaigns {
    return OperatorDummyData.managedCampaigns.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final matchesStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      return matchesCategory && matchesStatus;
    }).toList();
  }

  void _onBottomNavTap(int index) {
    navigateOperatorTab(
      context,
      currentIndex: 1,
      targetIndex: index,
      operatorName: widget.operatorName,
    );
  }

  void _showCreateCampaignPreview() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form Buat Kampanye (Preview UI)'),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openCampaignDetail(CampaignManagementItem campaign) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailKampanyePage(campaign: campaign),
      ),
    );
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
            operatorName: widget.operatorName ?? 'Operator Benevo',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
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
                      onPressed: _showCreateCampaignPreview,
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
                        options: OperatorDummyData.campaignCategories,
                        menuWidth: 190,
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
                              _selectedStatus =
                                  OperatorDummyData.campaignStatuses.firstWhere(
                                (s) => s.label == value,
                              );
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
                  if (campaigns.isEmpty)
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
                          onDisburseTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pencairan dana untuk ${campaign.title} (Preview UI)',
                                ),
                                backgroundColor: AppColors.primary,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        );
                      },
                    ),
                ],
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
