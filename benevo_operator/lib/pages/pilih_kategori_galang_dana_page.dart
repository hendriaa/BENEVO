import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/operator_navigation.dart';
import '../widgets/kategori_galang_dana_icon.dart';
import '../widgets/operator_bottom_nav_bar.dart';
import 'formulir_pengajuan_kampanye_page.dart';

/// Halaman Pilih Kategori Galang Dana untuk Mobile Operator BENEVO.
class PilihKategoriGalangDanaPage extends StatefulWidget {
  final String? operatorName;
  final ValueChanged<KategoriGalangDanaItem>? onCategorySelected;

  const PilihKategoriGalangDanaPage({
    super.key,
    this.operatorName,
    this.onCategorySelected,
  });

  @override
  State<PilihKategoriGalangDanaPage> createState() =>
      _PilihKategoriGalangDanaPageState();
}

class _PilihKategoriGalangDanaPageState
    extends State<PilihKategoriGalangDanaPage> {
  static const Color _appBarPurple = Color(0xFF6233AD);
  static const Color _primaryPurple = Color(0xFF583393);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _onBottomNavTap(int index) {
    navigateOperatorTab(
      context,
      currentIndex: 1,
      targetIndex: index,
      operatorName: widget.operatorName,
    );
  }

  void _showCategoryBottomSheet(KategoriGalangDanaItem category) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 256),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.modalTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E192B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.description,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF3E394B),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          key: const ValueKey('pilih_kategori_ini_button'),
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            widget.onCategorySelected?.call(category);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    FormulirPengajuanKampanyePage(
                                  category: category,
                                  operatorName: widget.operatorName,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Pilih kategori galang dana ini',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          key: const ValueKey('pilih_kategori_lain_button'),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _primaryPurple,
                            side: const BorderSide(
                              color: _primaryPurple,
                              width: 1.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Pilih kategori lain',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _primaryPurple,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _appBarPurple,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          key: const ValueKey('pilih_kategori_back_button'),
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Pilih Kategori galang dana',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: dummyKategoriGalangDanaList.length,
        itemBuilder: (context, index) {
          final category = dummyKategoriGalangDanaList[index];
          return _buildCategoryRow(category, index);
        },
      ),
      bottomNavigationBar: OperatorBottomNavBar(
        currentIndex: 1,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildCategoryRow(KategoriGalangDanaItem category, int index) {
    return InkWell(
      key: ValueKey('category_row_$index'),
      onTap: () => _showCategoryBottomSheet(category),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFECECEC),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            KategoriGalangDanaIcon(type: category.type, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E192B),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF2E2A36),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
