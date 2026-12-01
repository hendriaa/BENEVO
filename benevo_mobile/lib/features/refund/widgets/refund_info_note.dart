import 'package:flutter/material.dart';

/// Light purple-grey info note shown below the refund summary table.
class RefundInfoNote extends StatelessWidget {
  final String note;

  const RefundInfoNote({
    super.key,
    this.note = 'Saldo ini bisa dipakai untuk berdonasi ke kampanye lain.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE6F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        note,
        style: const TextStyle(
          fontSize: 12.5,
          color: Color(0xFF5A4F72),
          height: 1.5,
        ),
      ),
    );
  }
}
