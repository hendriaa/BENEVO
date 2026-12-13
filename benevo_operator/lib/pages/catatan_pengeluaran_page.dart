import 'dart:io' show Platform;
import 'package:benevo_mobile/core/services/auth_session.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_colors.dart';
import '../data/operator_dummy_data.dart';
import '../models/expense_record_item.dart';
import '../services/operator_api_service.dart';
import '../utils/operator_navigation.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import '../widgets/operator_top_app_bar.dart';

class CatatanPengeluaranPage extends StatefulWidget {
  final String? operatorName;
  final OperatorApiService? apiService;

  const CatatanPengeluaranPage({
    super.key,
    this.operatorName,
    this.apiService,
  });

  @override
  State<CatatanPengeluaranPage> createState() => _CatatanPengeluaranPageState();
}

class _CatatanPengeluaranPageState extends State<CatatanPengeluaranPage> {
  late final OperatorApiService _apiService;
  List<ExpenseRecordItem> _records = const [];
  bool _isLoading = false;
  String? _errorMessage;

  bool get _useLiveApi {
    if (widget.apiService != null) return true;
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    return AuthSession.instance.isLoggedIn || !isTest;
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? OperatorApiService.instance;
    if (!_useLiveApi) {
      _records = OperatorDummyData.expenseRecords;
    }

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    if (_useLiveApi) {
      _loadExpenses();
    }
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _apiService.fetchExpenses();
      if (!mounted) return;
      setState(() {
        _records = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          OperatorTopAppBar(
            title: 'Catatan Pengeluaran',
            operatorName: AuthSession.instance.userName ??
                widget.operatorName ??
                'Operator Benevo',
          ),
          Expanded(
            child: _isLoading && _records.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _errorMessage != null && _records.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _loadExpenses,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _useLiveApi ? _loadExpenses : () async {},
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 20),
                          child: _ExpenseRecordTable(records: _records),
                        ),
                      ),
          ),
        ],
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 3,
        onTap: (index) => navigateOperatorTab(
          context,
          currentIndex: 3,
          targetIndex: index,
          operatorName: widget.operatorName,
        ),
      ),
    );
  }
}

class _ExpenseRecordTable extends StatelessWidget {
  final List<ExpenseRecordItem> records;

  const _ExpenseRecordTable({required this.records});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFE5DFF0),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              color: const Color(0xFFCBBCE8),
              child: const IntrinsicHeight(
                child: Row(
                  children: [
                    _HeaderCell(text: 'Tanggal\n& Waktu', flex: 19),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Metode\nPencairan', flex: 17),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Kampanye', flex: 26),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Keterangan', flex: 22),
                    _HeaderDivider(),
                    _HeaderCell(text: 'Status', flex: 16),
                  ],
                ),
              ),
            ),
            if (records.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada catatan pengeluaran atau pengajuan pencairan.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              ...List.generate(records.length, (index) {
                final item = records[index];
                final rowColor = index.isEven
                    ? const Color(0xFFF3F1F7)
                    : AppColors.white;

                return Container(
                  decoration: BoxDecoration(
                    color: rowColor,
                    border: index < records.length - 1
                        ? const Border(
                            bottom: BorderSide(
                              color: Color(0xFFEAE6F2),
                              width: 1,
                            ),
                          )
                        : null,
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 19,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 10,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.date,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 9.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF4B4656),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.time,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF7D788C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 17,
                          text: item.disbursementMethod,
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 26,
                          text: item.campaignTitle,
                          fontSize: 8.5,
                        ),
                        const _BodyDivider(),
                        _BodyCell(
                          flex: 22,
                          text: item.description,
                          fontSize: 8.5,
                        ),
                        const _BodyDivider(),
                        Expanded(
                          flex: 16,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 8,
                              ),
                              child: _ExpenseStatusPill(status: item.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ExpenseStatusPill extends StatelessWidget {
  final ExpenseStatusType status;

  const _ExpenseStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color bgColor;
    late final Color textColor;

    switch (status) {
      case ExpenseStatusType.menunggu:
        bgColor = const Color(0xFFFDE6A2);
        textColor = const Color(0xFFA66F12);
      case ExpenseStatusType.disetujui:
        bgColor = const Color(0xFFC2F7C8);
        textColor = const Color(0xFF288840);
      case ExpenseStatusType.ditolak:
        bgColor = const Color(0xFFFCC8C8);
        textColor = const Color(0xFFC93B3B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 8.0,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell({
    required this.text,
    required this.flex,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9.0,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  final int flex;
  final String text;
  final double fontSize;

  const _BodyCell({
    required this.flex,
    required this.text,
    this.fontSize = 9.0,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF4B4656),
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderDivider extends StatelessWidget {
  const _HeaderDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      color: const Color(0xFFBCAADF),
    );
  }
}

class _BodyDivider extends StatelessWidget {
  const _BodyDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      color: const Color(0xFFEAE6F2),
    );
  }
}
