import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/auth_session.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/widgets/incognito_icon.dart';
import '../../operator_registration/services/operator_registration_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String userName;
  final String userHandle;
  final bool isAnonymous;
  final VoidCallback? onBackToHome;
  final void Function(String? name, String? handle)? onProfileUpdated;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userHandle,
    this.isAnonymous = false,
    this.onBackToHome,
    this.onProfileUpdated,
  });

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Yakin Anda mau Keluar dari\nAplikasi?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2C1952),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        OperatorRegistrationService.instance.clear();
                        await AuthService.instance.logout();
                        AuthSession.instance.clear();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF482D79),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Keluar',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Solid Purple Header "Informasi Akun" with back arrow
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (onBackToHome != null) {
                        onBackToHome!();
                      } else if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  const Text(
                    'Informasi Akun',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Profile details card (White background)
        Expanded(
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Avatar
                  if (isAnonymous)
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: Color(0xFFA5A5A5),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: IncognitoIcon(
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD6D6D6),
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: (AuthService.instance.currentUser?.avatar != null &&
                                AuthService.instance.currentUser!.avatar!.isNotEmpty)
                            ? Image.network(
                                AuthService.instance.currentUser!.avatar!,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.person,
                                  color: Color(0xFF757575),
                                  size: 56,
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                color: Color(0xFF757575),
                                size: 56,
                              ),
                      ),
                    ),

                  const SizedBox(height: 14),

                  // Username / Display Name
                  Text(
                    isAnonymous ? 'Anonymous #03' : userName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF333333),
                      letterSpacing: -0.3,
                    ),
                  ),

                  // If logged in: Show handle and "Edit Profil" button
                  if (!isAnonymous) ...[
                    const SizedBox(height: 3),
                    Text(
                      userHandle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF8E8E93),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(
                              currentName: userName,
                              currentHandle: userHandle,
                            ),
                          ),
                        );
                        if (result != null && result is Map<String, dynamic>) {
                          onProfileUpdated?.call(
                            result['name'] as String?,
                            result['handle'] as String?,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF40286E),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF40286E)
                                  .withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 13.5,
                              color: Colors.white,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Edit Profil',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Thick Divider Separator (8px light grey bar)
                  Container(
                    height: 8,
                    width: double.infinity,
                    color: const Color(0xFFE8E8EC),
                  ),

                  // "Log Out" Item
                  InkWell(
                    onTap: () => _showLogoutDialog(context),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 16.0,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          SizedBox(width: 14),
                          Text(
                            'Log Out',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD32F2F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF0F0F3),
                  ),

                  const SizedBox(height: 90), // Bottom padding for floating nav bar
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
