import 'package:flutter/material.dart';
import '../../../core/services/auth_session.dart';
import '../services/operator_registration_service.dart';
import '../widgets/operator_intro_view.dart';
import '../widgets/operator_login_required_view.dart';
import 'operator_registration_form_screen.dart';
import 'operator_registration_pending_screen.dart';
import 'operator_registration_rejected_screen.dart';

class OperatorRegistrationIntroScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;
  final bool isAnonymous;

  const OperatorRegistrationIntroScreen({
    super.key,
    this.onBackToHome,
    this.isAnonymous = false,
  });

  bool get _isAccessBlocked =>
      isAnonymous || !AuthSession.instance.isRegisteredDonatur;

  void _handleAction(BuildContext context) {
    if (_isAccessBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan login terlebih dahulu untuk mendaftar menjadi Operator.',
          ),
          backgroundColor: Color(0xFFD32F2F),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final status = OperatorRegistrationService.instance.status;
    final Widget target = switch (status) {
      OperatorRegistrationStatus.pending =>
        OperatorRegistrationPendingScreen(onBackToHome: onBackToHome),
      OperatorRegistrationStatus.rejected =>
        OperatorRegistrationRejectedScreen(onBackToHome: onBackToHome),
      OperatorRegistrationStatus.notRegistered ||
      OperatorRegistrationStatus.approved =>
        OperatorRegistrationFormScreen(
          onBackToHome: onBackToHome,
          isAnonymous: isAnonymous,
        ),
    };
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => target),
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
    return ListenableBuilder(
      listenable: AuthSession.instance,
      builder: (context, _) {
        if (_isAccessBlocked) {
          return OperatorLoginRequiredView(onBackToHome: onBackToHome);
        }

        return OperatorIntroView(
          title: 'Daftar menjadi Operator',
          buttonText: 'Daftar Sekarang',
          onBack: () => _handleBack(context),
          onAction: () => _handleAction(context),
        );
      },
    );
  }
}
