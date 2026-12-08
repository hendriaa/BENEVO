import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/campaign_management_item.dart';
import '../models/operator_dashboard_data.dart';

class CampaignManagementCard extends StatelessWidget {
  final CampaignManagementItem campaign;
  final VoidCallback? onTap;
  final VoidCallback? onDisburseTap;

  const CampaignManagementCard({
    super.key,
    required this.campaign,
    this.onTap,
    this.onDisburseTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFrozen = campaign.status == CampaignStatusType.dibekukan;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    campaign.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (campaign.canDisburse) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: onDisburseTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'cairkan dana',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                _StatusBadge(status: campaign.status),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: campaign.progressFraction,
                minHeight: 5.5,
                backgroundColor: AppColors.progressTrack,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 11.5),
                    children: [
                      TextSpan(
                        text: OperatorDashboardData.formatDotNumber(
                          campaign.collectedAmount,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryIndigo,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' / ${OperatorDashboardData.formatDotNumber(campaign.targetAmount)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${campaign.progressPercent}%',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryIndigo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEBF7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    campaign.categoryBadge,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryIndigo,
                    ),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isFrozen
                          ? const Color(0xFFA09BAE)
                          : AppColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Sisa Waktu : '),
                      TextSpan(
                        text: '${campaign.remainingDays} hari',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isFrozen
                              ? const Color(0xFFA09BAE)
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final CampaignStatusType status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color bgColor;
    late final Color textColor;

    switch (status) {
      case CampaignStatusType.menunggu:
        bgColor = const Color(0xFFE59A1A);
        textColor = AppColors.white;
      case CampaignStatusType.aktif:
        bgColor = const Color(0xFFC8F7CE);
        textColor = const Color(0xFF2E8B45);
      case CampaignStatusType.selesai:
        bgColor = const Color(0xFFFCF3AE);
        textColor = const Color(0xFF9C8418);
      case CampaignStatusType.dibekukan:
        bgColor = const Color(0xFFD6EEFF);
        textColor = const Color(0xFF2B7BBB);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.badgeText,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
