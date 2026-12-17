import 'package:flutter/material.dart';
import '../models/campaign_model.dart';
import '../widgets/campaign_info_scaffold.dart';

class KabarTerbaruScreen extends StatelessWidget {
  final CampaignModel? campaign;

  const KabarTerbaruScreen({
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
    final photoPath = c.imageUrl.isNotEmpty
        ? c.imageUrl
        : 'assets/images/campaigns/feat_ntt_photo.png';

    return CampaignInfoScaffold(
      appBarTitle: 'Kabar Terbaru',
      avatarUrl: c.organizerAvatarUrl,
      updateTitle: 'Penyerahan 2000 kotak dus sembako ke pengungsian NTT',
      updateDate: '26 Agustus 2026',
      bodyChildren: [
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: photoPath.startsWith('assets/')
              ? Image.asset(
                  photoPath,
                  width: double.infinity,
                  height: 195,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _photoPlaceholder(),
                )
              : Image.network(
                  photoPath,
                  width: double.infinity,
                  height: 195,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _photoPlaceholder(),
                ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Pada tanggal 26 Agustus 2026, dilaksanakan kegiatan penyerahan bantuan kemanusiaan berupa 2.000 kotak dus sembako untuk warga yang mengungsi akibat bencana di Nusa Tenggara Timur (NTT). Kegiatan ini merupakan bagian dari program kepedulian terhadap korban bencana alam yang melanda wilayah tersebut, dengan tujuan membantu meringankan beban logistik para pengungsi yang kehilangan tempat tinggal dan sumber penghidupan.',
          style: _paragraphStyle,
        ),
        const SizedBox(height: 12),
        const Text(
          'Dalam dokumentasi terlihat sejumlah perwakilan menyerahkan bantuan secara simbolis di depan truk pengangkut logistik berwarna kuning, dengan spanduk besar bertuliskan "PEDULI NUSA TENGGARA TIMUR" sebagai latar belakang acara. Turut terlihat papan informasi bertuliskan penyerahan 15 ton santunan logistik beserta perangkat starlink dari pihak penyelenggara untuk korban gempa NTT, menandakan bahwa bantuan yang diberikan tidak hanya berupa sembako, tetapi juga mencakup dukungan komunikasi bagi wilayah terdampak.',
          style: _paragraphStyle,
        ),
        const SizedBox(height: 12),
        const Text(
          'Momen penyerahan bantuan ini turut dihadiri oleh berbagai pihak, termasuk perwakilan komunitas lokal dan tokoh masyarakat setempat, yang tampak menyaksikan langsung prosesi serah terima bantuan. Kegiatan seperti ini menjadi salah satu bentuk nyata kolaborasi berbagai pihak dalam merespons kondisi darurat, sekaligus menunjukkan pentingnya sinergi antara pemerintah, lembaga, dan masyarakat dalam membantu pemulihan wilayah pascabencana di NTT.',
          style: _paragraphStyle,
        ),
      ],
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      width: double.infinity,
      height: 195,
      color: const Color(0xFFE6DFF2),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: Color(0xFF53388A),
        ),
      ),
    );
  }
}
