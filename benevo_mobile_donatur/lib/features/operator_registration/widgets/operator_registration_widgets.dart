import 'package:flutter/material.dart';

/// Shared AppBar for operator registration form and status screens.
AppBar buildOperatorRegistrationAppBar(
  BuildContext context, {
  String title = 'Daftar menjadi Operator',
  VoidCallback? onBack,
}) {
  return AppBar(
    backgroundColor: const Color(0xFF4E2E9A),
    elevation: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: Colors.white,
        size: 19,
      ),
      onPressed: onBack ?? () => Navigator.of(context).pop(),
    ),
    titleSpacing: 0,
    title: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    ),
  );
}

/// Shared light-lavender info card used across registration screens.
class OperatorInfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const OperatorInfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFD8CEE8),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

/// Primary filled purple button for operator registration actions.
class OperatorPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const OperatorPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4E2E9A),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Secondary outlined button for operator registration screens.
class OperatorOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const OperatorOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF1E192B),
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: Color(0xFF4E2E9A),
            width: 1.3,
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E192B),
          ),
        ),
      ),
    );
  }
}
