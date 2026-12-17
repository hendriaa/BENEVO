import 'package:flutter/material.dart';

/// Summary table on the refund detail page, listing campaign name,
/// donation amount, and the amount returned to the savings (celengan).
class RefundSummaryTable extends StatelessWidget {
  final String campaignName;
  final String donationAmount;
  final String refundAmount;

  const RefundSummaryTable({
    super.key,
    this.campaignName = 'Darurat Karhutla Kalimantan',
    this.donationAmount = 'Rp 100.000',
    this.refundAmount = '+ Rp 100.000',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(
          label: 'Kampanye',
          value: campaignName,
          valueBold: true,
        ),
        const Divider(height: 20, thickness: 0.8, color: Color(0xFFE0D8F0)),
        _buildRow(
          label: 'Donasi Anda',
          value: donationAmount,
          valueBold: true,
        ),
        const Divider(height: 20, thickness: 0.8, color: Color(0xFFE0D8F0)),
        _buildRow(
          label: 'Dikembalikan ke Celengan',
          value: refundAmount,
          valueBold: true,
          valueColor: const Color(0xFF1E9E4A),
        ),
      ],
    );
  }

  Widget _buildRow({
    required String label,
    required String value,
    bool valueBold = false,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7A6F8B),
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: valueBold ? FontWeight.w700 : FontWeight.w400,
              color: valueColor ?? const Color(0xFF1E192B),
            ),
          ),
        ),
      ],
    );
  }
}
