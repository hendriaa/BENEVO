import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../widgets/operator_top_app_bar.dart';
import 'login_page.dart';

/// Halaman Profil Mobile Operator BENEVO.
class ProfilPage extends StatefulWidget {
  final String? operatorName;

  const ProfilPage({
    super.key,
    this.operatorName,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const Color _profilePurple = Color(0xFF432178);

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

  void _handleLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        (widget.operatorName != null && widget.operatorName!.trim().isNotEmpty)
            ? widget.operatorName!.trim()
            : 'Operator #025';

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OperatorTopAppBar(
            title: 'Profil',
            operatorName: displayName,
            isProfilePage: true,
          ),
          Container(
            width: double.infinity,
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_circle,
                  size: 112,
                  color: _profilePurple,
                ),
                const SizedBox(height: 8),
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _profilePurple,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 8,
            color: const Color(0xFFDAD8DF),
          ),
          Material(
            color: AppColors.white,
            child: InkWell(
              key: const ValueKey('operator_logout_button'),
              onTap: _handleLogout,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 22,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 16),
                    Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
