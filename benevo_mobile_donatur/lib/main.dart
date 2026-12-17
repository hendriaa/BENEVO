import 'package:flutter/material.dart';
import 'core/constants/colors.dart';
import 'core/services/auth_service.dart';
import 'core/services/auth_session.dart';
import 'features/auth/screens/splash_screen.dart';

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
      home: const SplashScreen(),
    );
  }
}
