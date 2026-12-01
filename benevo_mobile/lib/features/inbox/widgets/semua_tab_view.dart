import 'package:flutter/material.dart';
import 'kabar_tab_view.dart';
import 'refund_notification_row.dart';
import 'riwayat_tab_view.dart';
import 'status_tab_view.dart';

class SemuaTabView extends StatelessWidget {
  const SemuaTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      const RefundNotificationRow(),
      RiwayatItemRow(item: RiwayatTabView.items[0]),
      KabarItemRow(item: KabarTabView.items[0]),
      StatusItemRow(item: StatusTabView.items[1]),
    ];

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFE8E4F0),
      ),
      itemBuilder: (_, index) => rows[index],
    );
  }
}
