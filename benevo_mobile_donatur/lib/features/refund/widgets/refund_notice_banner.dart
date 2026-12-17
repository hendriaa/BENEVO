import 'package:flutter/material.dart';

/// Yellow warning banner shown on the refund detail page explaining
/// why the campaign was stopped.
class RefundNoticeBanner extends StatelessWidget {
  /// The campaign name, rendered in bold inside the notice text.
  final String campaignName;

  const RefundNoticeBanner({
    super.key,
    this.campaignName = 'Darurat Karhutla Kalimantan',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8C94A), width: 1),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF5A4800),
            height: 1.5,
          ),
          children: [
            const TextSpan(
              text: 'Kampanye yang menyelenggarakan donasi untuk ',
            ),
            TextSpan(
              text: campaignName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const TextSpan(
              text:
                  ' resmi dihentikan ',
            ),
            const TextSpan(
              text:
                  'disebabkan oleh operator yang tidak bertanggung jawab atas penggunaan dana dalam kampanye.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
