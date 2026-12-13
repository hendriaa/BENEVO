import 'package:flutter/material.dart';
import '../models/campaign_model.dart';
import '../widgets/campaign_info_scaffold.dart';

class PenggunaanDanaScreen extends StatelessWidget {
  final CampaignModel? campaign;

  const PenggunaanDanaScreen({
    super.key,
    this.campaign,
  });

  static const _paragraphStyle = TextStyle(
    fontSize: 12,
    color: Color(0xFF2B2B2B),
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    final c = campaign ?? CampaignModel.nttEarthquakeCampaign;

    return CampaignInfoScaffold(
      appBarTitle: 'Penggunaan Dana',
      avatarUrl: c.organizerAvatarUrl,
      updateTitle: 'Penyerahan 2000 kotak dus sembako ke pengungsian NTT',
      updateDate: '26 Agustus 2026',
      bodyChildren: const [
        Text(
          'Pencairan Dana sebesar Rp387.000.000',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A1A),
            letterSpacing: -0.2,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Ke rekening BCA *** **** **** ***** 3467 a/n Bagas Nugroho',
          style: TextStyle(
            fontSize: 11.5,
            color: Color(0xFF6B6B6B),
          ),
        ),
        SizedBox(height: 14),
        Text(
          'Dana sebesar Rp387.000.000 yang berhasil dihimpun dari kampanye "Penyerahan 2000 Kotak Dus Sembako ke Pengungsian NTT" telah dicairkan dan disalurkan sepenuhnya untuk kebutuhan mendesak para pengungsi korban bencana di Nusa Tenggara Timur. Pencairan dana ini dilakukan setelah proses verifikasi kebutuhan lapangan bersama tim operator kampanye, guna memastikan bantuan yang diberikan tepat sasaran dan sesuai dengan kondisi terkini di lokasi pengungsian.',
          style: _paragraphStyle,
        ),
        SizedBox(height: 12),
        Text(
          'Dana tersebut dialokasikan untuk pengadaan 2.000 kotak dus sembako, yang masing-masing berisi kebutuhan pokok seperti beras, minyak goreng, gula, mi instan, dan bahan makanan lainnya. Selain itu, sebagian dana juga digunakan untuk biaya distribusi dan pengangkutan logistik dari titik pengumpulan menuju lokasi pengungsian, mengingat medan yang harus ditempuh cukup menantang akibat kondisi pascabencana.',
          style: _paragraphStyle,
        ),
        SizedBox(height: 12),
        Text(
          'Seluruh proses penggunaan dana ini telah didokumentasikan dan dapat diakses oleh donatur sebagai bentuk transparansi Benevo, mulai dari bukti pencairan, dokumentasi distribusi, hingga laporan akhir penyaluran bantuan. Dengan adanya laporan penggunaan dana yang jelas ini, donatur dapat memastikan bahwa kontribusi yang mereka berikan benar-benar sampai kepada pihak yang membutuhkan dan digunakan sesuai dengan tujuan awal kampanye.',
          style: _paragraphStyle,
        ),
      ],
    );
  }
}
