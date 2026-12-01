import 'package:flutter/material.dart';
import '../widgets/semua_tab_view.dart';
import '../widgets/riwayat_tab_view.dart';
import '../widgets/kabar_tab_view.dart';
import '../widgets/status_tab_view.dart';

class InboxScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final int initialTabIndex;

  const InboxScreen({
    super.key,
    this.onBackToHome,
    this.initialTabIndex = 0,
  });

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF53388A),
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else if (widget.onBackToHome != null) {
              widget.onBackToHome!();
            }
          },
        ),
        titleSpacing: 0,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          // White TabBar Container (Semua, Riwayat, Kabar, Status)
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF53388A),
              indicatorWeight: 2.5,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: const Color(0xFF53388A),
              unselectedLabelColor: const Color(0xFF888496),
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'Semua'),
                Tab(text: 'Riwayat'),
                Tab(text: 'Kabar'),
                Tab(text: 'Status'),
              ],
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFE8E4F0),
          ),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                SemuaTabView(),
                RiwayatTabView(),
                KabarTabView(),
                StatusTabView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
