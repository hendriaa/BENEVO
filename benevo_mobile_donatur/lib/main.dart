import 'package:flutter/material.dart';
import 'core/constants/colors.dart';
import 'core/services/auth_service.dart';
import 'core/services/auth_session.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/donation/screens/campaign_detail_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.restoreSession();
  final restoredUser = AuthService.instance.currentUser;
  final restoredToken = AuthService.instance.token;
  if (restoredUser != null && restoredToken != null && restoredToken.isNotEmpty) {
    AuthSession.instance.setSession(
      token: restoredToken,
      userId: restoredUser.userId,
      userName: restoredUser.name,
      userEmail: restoredUser.email,
      userRole: restoredUser.role,
    );
  }
  runApp(const BenevoApp());
}

class BenevoApp extends StatelessWidget {
  const BenevoApp({super.key});

  String? _extractShareCode(String? routeName) {
    if (routeName == null || routeName.isEmpty) return null;
    final uri = Uri.tryParse(routeName);
    if (uri == null) return null;

    if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 's') {
      return uri.pathSegments[1];
    }
    if (uri.scheme == 'benevo' &&
        uri.host == 'campaign' &&
        uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }
    final queryShare = uri.queryParameters['share'];
    if (queryShare != null && queryShare.isNotEmpty) {
      return queryShare;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Benevo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        splashFactory: InkRipple.splashFactory,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
      ),
      onGenerateRoute: (settings) {
        final shareCode = _extractShareCode(settings.name);
        if (shareCode != null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => CampaignDetailScreen(shareCode: shareCode),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
