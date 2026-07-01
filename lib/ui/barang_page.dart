import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../model/barang_model.dart';
import '../widget/ui_components.dart';
import 'barang_detail_page.dart';
import 'barang_form_page.dart';
import 'barang_keluar_page.dart';
import 'dashboard_page.dart';
import 'profile_page.dart';
import 'report_page.dart';

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final _searchC = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<BarangModel> get _filtered {
    final keyword = _searchC.text.toLowerCase().trim();
    if (keyword.isEmpty) return AppData.barangList;
    return AppData.barangList.where((barang) {
      return barang.kode.toLowerCase().contains(keyword) ||
          barang.nama.toLowerCase().contains(keyword) ||
          barang.kategori.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      await AppData.fetchBarang();
      await AppData.fetchReport();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;
    final lowStock = AppData.barangList.where((b) => b.jumlah <= 50).length;
    final outStock = AppData.barangList.where((b) => b.jumlah <= 0).length;

    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.background.withValues(alpha: 0.78),
                leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
                title: const Text('Inventory', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                actions: [IconButton(onPressed: _refresh, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh))],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  GlassCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: TextField(controller: _searchC, onChanged: (_) => setState(() {}), decoration: const InputDecoration(icon: Icon(Icons.search, color: AppColors.muted), border: InputBorder.none, hintText: 'Search product name or code...', hintStyle: TextStyle(color: AppColors.muted)))),
                  const SizedBox(height: 20),
                  GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.18, crossAxisSpacing: 12, mainAxisSpacing: 12, children: [
                    GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total Inventory', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)), const Spacer(), Text('${AppData.barangList.length}', style: const TextStyle(color: AppColors.primary, fontSize: 34, fontWeight: FontWeight.w900)), const Text('Database Laragon', style: TextStyle(color: AppColors.secondary, fontSize: 12))])),
                    GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Low Stock', style: TextStyle(color: AppColors.muted)), const Spacer(), Text('$lowStock', style: const TextStyle(color: AppColors.tertiary, fontSize: 28, fontWeight: FontWeight.w900)), Text('Out: $outStock', style: const TextStyle(color: AppColors.error, fontSize: 12))])),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: GradientButton(text: 'Tambah Barang', icon: Icons.add, onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangFormPage())); await _refresh(); })),
                    const SizedBox(width: 12),
                    Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangKeluarPage())); await _refresh(); }, icon: const Icon(Icons.call_made), label: const Text('Barang Keluar'))),
                  ]),
                  const SizedBox(height: 24),
                  const Text('Inventory Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 14),
                  if (data.isEmpty) const GlassCard(child: Center(child: Text('Data tidak ditemukan.', style: TextStyle(color: AppColors.muted)))) else ...data.map(_productCard),
                ])),
              ),
            ]),
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.primaryContainer, onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangFormPage())); await _refresh(); }, child: const Icon(Icons.add, color: Colors.white)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface.withValues(alpha: 0.95),
        selectedIndex: 1,
        indicatorColor: AppColors.primaryContainer.withValues(alpha: 0.25),
        onDestinationSelected: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
          if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReportPage()));
          if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.analytics_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _productCard(BarangModel barang) {
    final statusColor = barang.jumlah <= 0 ? AppColors.error : barang.stokMenipis ? AppColors.tertiary : AppColors.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        radius: 28,
        onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => BarangDetailPage(kodeBarang: barang.kode))); await _refresh(); },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(22), child: Stack(children: [
            ProductImage(imagePath: barang.gambarUrl, width: double.infinity, height: 185),
            Positioned(top: 12, left: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(30)), child: Text(barang.status, style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900)))),
          ])),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: Text(barang.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))), const Icon(Icons.more_vert, color: AppColors.muted)]),
          Text('SKU: ${barang.kode}', style: const TextStyle(color: AppColors.muted, fontSize: 12, fontFamily: 'monospace')),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12),
          Row(children: [Expanded(child: _miniInfo('Price / Unit', _rupiah(barang.harga), AppColors.secondary)), Expanded(child: _miniInfo('Stock Level', '${barang.jumlah} pcs', null))]),
        ]),
      ),
    );
  }

  Widget _miniInfo(String label, String value, Color? color) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)), const SizedBox(height: 4), Text(value, style: TextStyle(color: color ?? AppColors.text, fontWeight: FontWeight.w900))]);

  String _rupiah(int angka) => 'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\\d{1,3})(?=(\\d{3})+(?!\\d))'), (m) => '${m[1]}.')}';
}
