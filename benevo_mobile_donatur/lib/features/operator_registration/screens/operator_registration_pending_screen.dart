import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/operator_registration_widgets.dart';

class OperatorRegistrationPendingScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const OperatorRegistrationPendingScreen({
    super.key,
    this.onBackToHome,
  });

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onBackToHome?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: buildOperatorRegistrationAppBar(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Status Card
              OperatorInfoCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 22,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Color(0xFF5D3AA8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.access_time_filled_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Menunggu Tinjauan Admin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E192B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pendaftaran Anda sudah terkirim. Admin sedang meninjau data dan dokumen Anda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6B657B),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 3-step Status Checklist
              _buildStepItem(
                label: 'Pendaftaran Terkirim',
                isCompleted: true,
              ),
              const SizedBox(height: 14),
              _buildStepItem(
                label: 'Ditinjau Admin',
                isCompleted: false,
              ),
              const SizedBox(height: 14),
              _buildStepItem(
                label: 'Disetujui, akun operator aktif',
                isCompleted: false,
              ),

              const SizedBox(height: 24),

              const Text(
                'Setelah disetujui, Anda akan diarahkan ke akun Operator dan dapat membuat kampanye.',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E192B),
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 16),

              // Kembali ke Beranda Outlined Button
              OperatorOutlinedButton(
                label: 'Kembali ke Beranda',
                onPressed: () => _goHome(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem({
    required String label,
    required bool isCompleted,
  }) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isCompleted ? const Color(0xFF1B9E28) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isCompleted
                  ? const Color(0xFF1B9E28)
                  : const Color(0xFF6B657B),
              width: 1.6,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: isCompleted ? Colors.white : const Color(0xFF6B657B),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w400,
            color: isCompleted
                ? const Color(0xFF1E192B)
                : const Color(0xFF757185),
          ),
        ),
      ],
    );
  }
}
