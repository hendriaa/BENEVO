import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:benevo_mobile/features/auth/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'config/app_colors.dart';
import 'pages/dashboard_page.dart';
import 'utils/operator_navigation.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BenevoOperatorApp());
}

class BenevoOperatorApp extends StatefulWidget {
  const BenevoOperatorApp({super.key});

  @override
  State<BenevoOperatorApp> createState() => _BenevoOperatorAppState();
}

class _BenevoOperatorAppState extends State<BenevoOperatorApp> {
  @override
  void initState() {
    super.initState();
    AuthSession.instance.onSessionExpired = handleOperatorSessionExpired;
  }

  @override
  void dispose() {
    if (AuthSession.instance.onSessionExpired == handleOperatorSessionExpired) {
      AuthSession.instance.onSessionExpired = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: operatorNavigatorKey,
      title: 'BENEVO Operator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        splashFactory: InkRipple.splashFactory,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
      ),
      home: SplashScreen(
        sessionRestorer: () =>
            AuthSession.instance.restoreAndVerifySession(requiredRole: 'operator'),
        authenticatedScreenBuilder: (_) => DashboardPage(
          operatorName: AuthSession.instance.userName,
        ),
        nextScreenBuilder: (_) => buildOperatorLoginScreen(),
      ),
    );
  }
}
