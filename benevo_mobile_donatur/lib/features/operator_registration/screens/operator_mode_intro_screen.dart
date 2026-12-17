import 'package:flutter/material.dart';
import '../services/operator_registration_service.dart';
import '../widgets/operator_intro_view.dart';
import 'operator_mode_dashboard_screen.dart';

class OperatorModeIntroScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const OperatorModeIntroScreen({
    super.key,
    this.onBackToHome,
  });

  void _enterOperatorMode(BuildContext context) {
    OperatorRegistrationService.instance.switchToOperatorMode();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const OperatorModeDashboardScreen(),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (onBackToHome != null) {
      onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return OperatorIntroView(
      title: 'Mode Operator',
      buttonText: 'Masuk Sebagai Operator',
      onBack: () => _handleBack(context),
      onAction: () => _enterOperatorMode(context),
    );
  }
}
