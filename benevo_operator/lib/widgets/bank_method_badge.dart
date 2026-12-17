import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class BankMethodBadge extends StatelessWidget {
  final String bankLabel;

  const BankMethodBadge({
    super.key,
    required this.bankLabel,
  });

  @override
  Widget build(BuildContext context) {
    final upper = bankLabel.toUpperCase();

    if (upper.contains('BCA')) {
      return const SizedBox(
        width: 46,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_balance_rounded,
                size: 11,
                color: Color(0xFF00529C),
              ),
              SizedBox(width: 2),
              Text(
                'BCA',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF00529C),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (upper.contains('MANDIRI')) {
      return SizedBox(
        width: 46,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Text(
              'mandiri',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF003D79),
              ),
            ),
            Positioned(
              right: 4,
              top: -2,
              child: Container(
                width: 14,
                height: 2.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4B400),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox(
      width: 46,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'BNI',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: Color(0xFF005E6A),
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentTypeBadge extends StatelessWidget {
  final String fileType;

  const DocumentTypeBadge({
    super.key,
    required this.fileType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 26,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        fileType.toUpperCase(),
        style: const TextStyle(
          fontSize: 6.5,
          fontWeight: FontWeight.w800,
          color: AppColors.white,
        ),
      ),
    );
  }
}
