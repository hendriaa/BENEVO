import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../pages/profil_page.dart';
import 'benevo_logo.dart';
import 'notifikasi_popover.dart';

class OperatorTopAppBar extends StatelessWidget {
  final String title;
  final String operatorName;
  final int unreadNotificationsCount;
  final bool isProfilePage;

  const OperatorTopAppBar({
    super.key,
    required this.title,
    this.operatorName = 'Operator #025',
    this.unreadNotificationsCount = 3,
    this.isProfilePage = false,
  });

  void _openNotifications(BuildContext context, BuildContext bellContext) {
    showNotifikasiPopover(context, anchorContext: bellContext);
  }

  void _openProfilePage(BuildContext context) {
    if (isProfilePage) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilPage(operatorName: operatorName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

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
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryIndigo,
              ),
            ),
          ),
          Builder(
            builder: (bellContext) {
              return InkWell(
                key: const ValueKey('operator_notification_button'),
                onTap: () => _openNotifications(context, bellContext),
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
                            color: unreadNotificationsCount > 0
                                ? AppColors.error
                                : const Color(0xFF9C27B0),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          InkWell(
            key: const ValueKey('operator_profile_button'),
            onTap: () => _openProfilePage(context),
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
}
