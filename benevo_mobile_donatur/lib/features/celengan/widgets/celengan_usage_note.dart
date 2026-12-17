import 'package:flutter/material.dart';

/// Light purple-grey usage note box on the Celengan screen, explaining
/// how the balance can be used for donations.
class CelenganUsageNote extends StatelessWidget {
  final String note;

  const CelenganUsageNote({
    super.key,
    this.note =
        'Saldo dapat dipakai untuk donasi ke kampanye mana pun. jika, nominal anda '
            'kurang atau ingin memiliki potongan, anda cukup mendonasikan selisihnya.',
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
