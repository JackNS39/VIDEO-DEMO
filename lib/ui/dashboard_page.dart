import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../widget/ui_components.dart';
import 'barang_form_page.dart';
import 'barang_keluar_page.dart';
import 'barang_page.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'report_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      await AppData.fetchBarang();
      await AppData.fetchReport();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AppData.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final totalBarang = AppData.barangList.length;
    final totalStok = AppData.barangList.fold<int>(0, (sum, item) => sum + item.jumlah);
    final totalNilai = AppData.barangList.fold<int>(0, (sum, item) => sum + (item.harga * item.jumlah));
    final stokMenipis = AppData.barangList.where((b) => b.stokMenipis).toList();
    final analisis = AppData.analisisMingguan();
    final maxChart = analisis.values.expand((e) => [e['masuk'] ?? 0, e['keluar'] ?? 0]).fold<int>(0, (m, v) => v > m ? v : m);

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
                title: const Text('GrosirKu', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                actions: [
                  IconButton(onPressed: _refresh, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh)),
                  IconButton(onPressed: _logout, icon: const Icon(Icons.logout, color: AppColors.error)),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  Text('Halo, ${AppData.currentUserName ?? 'Admin User'}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text('Data dashboard diambil dari database Laragon.', style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 22),
                  GridView.count(
                    crossAxisCount: 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.4,
                    mainAxisSpacing: 12,
                    children: [
                      _summaryCard(Icons.inventory_2, 'Total Barang', '$totalBarang', AppColors.primary),
                      _summaryCard(Icons.dataset, 'Total Stok', '$totalStok', AppColors.secondary),
                      _summaryCard(Icons.payments, 'Nilai Barang', _rupiahSingkat(totalNilai), AppColors.tertiary),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text('Menu Cepat', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 3.2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _menuButton(Icons.storage, 'Data Barang', AppColors.primary, () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangPage())); await _refresh(); }),
                      _menuButton(Icons.add_box, 'Tambah Barang', AppColors.secondary, () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangFormPage())); await _refresh(); }),
                      _menuButton(Icons.call_made, 'Barang Keluar', AppColors.tertiary, () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangKeluarPage())); await _refresh(); }),
                      _menuButton(Icons.analytics, 'Laporan', AppColors.primary, () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportPage())); await _refresh(); }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Analisis Stok Mingguan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    const Text('Data real dari API Laragon', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _miniReportBox('Masuk Minggu Ini', '${AppData.totalStokMasukMingguIni()} pcs', AppColors.primary)),
                      const SizedBox(width: 10),
                      Expanded(child: _miniReportBox('Keluar Minggu Ini', '${AppData.totalStokKeluarMingguIni()} pcs', AppColors.secondary)),
                    ]),
                    const SizedBox(height: 18),
                    SizedBox(height: 170, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      _ChartDay(day: 'Sen', masuk: analisis[1]!['masuk']!, keluar: analisis[1]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Sel', masuk: analisis[2]!['masuk']!, keluar: analisis[2]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Rab', masuk: analisis[3]!['masuk']!, keluar: analisis[3]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Kam', masuk: analisis[4]!['masuk']!, keluar: analisis[4]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Jum', masuk: analisis[5]!['masuk']!, keluar: analisis[5]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Sab', masuk: analisis[6]!['masuk']!, keluar: analisis[6]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Min', masuk: analisis[7]!['masuk']!, keluar: analisis[7]!['keluar']!, maxValue: maxChart),
                    ])),
                  ])),
                  const SizedBox(height: 24),
                  const Text('Stok Menipis', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  if (stokMenipis.isEmpty) const GlassCard(child: Text('Belum ada barang dengan stok menipis.', style: TextStyle(color: AppColors.muted))) else ...stokMenipis.take(3).map(_lowStockTile),
                ])),
              )
            ]),
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.primaryContainer, onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangFormPage())); await _refresh(); }, child: const Icon(Icons.add, color: Colors.white)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface.withValues(alpha: 0.95),
        selectedIndex: 0,
        indicatorColor: AppColors.primaryContainer.withValues(alpha: 0.25),
        onDestinationSelected: (index) async {
          if (index == 1) await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangPage()));
          if (index == 2) await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportPage()));
          if (index == 3) await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
          await _refresh();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.analytics_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _summaryCard(IconData icon, String label, String value, Color color) => GlassCard(child: Row(children: [
    Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: color.withValues(alpha: 0.17), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
    const SizedBox(width: 14),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(label.toUpperCase(), style: const TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
      Text(value, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 30, fontWeight: FontWeight.w900)),
    ])),
  ]));

  Widget _menuButton(IconData icon, String label, Color color, VoidCallback onTap) => GlassCard(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), radius: 18, onTap: onTap, child: Row(children: [Icon(icon, color: color), const SizedBox(width: 8), Expanded(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)))]));
  Widget _miniReportBox(String label, String value, Color color) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: 0.25))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)), const SizedBox(height: 4), Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16))]));

  Widget _lowStockTile(barang) => Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(padding: const EdgeInsets.all(12), child: Row(children: [
    ProductImage(imagePath: barang.gambarUrl, width: 58, height: 58, borderRadius: BorderRadius.circular(14)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(barang.nama, style: const TextStyle(fontWeight: FontWeight.w800)), Text(barang.lokasi, style: const TextStyle(color: AppColors.muted, fontSize: 12))])),
    Text('${barang.jumlah} Pcs', style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w900)),
  ])));

  String _rupiahSingkat(int value) {
    if (value >= 1000000000) return 'Rp ${(value / 1000000000).toStringAsFixed(1)}M';
    if (value >= 1000000) return 'Rp ${(value / 1000000).toStringAsFixed(1)}Jt';
    return 'Rp $value';
  }
}

class _ChartDay extends StatelessWidget {
  final String day;
  final int masuk;
  final int keluar;
  final int maxValue;
  const _ChartDay({required this.day, required this.masuk, required this.keluar, required this.maxValue});

  double _height(int value) {
    if (maxValue <= 0 || value <= 0) return 8;
    final hasil = (value / maxValue) * 110;
    return hasil < 8 ? 8 : hasil;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Tooltip(message: '$day\\nMasuk: $masuk pcs\\nKeluar: $keluar pcs', child: Column(children: [
      Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Container(width: 9, height: _height(masuk), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20))),
        const SizedBox(width: 4),
        Container(width: 9, height: _height(keluar), decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(20))),
      ])),
      const SizedBox(height: 8),
      Text(day, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
      Text('${masuk + keluar}', style: const TextStyle(color: AppColors.muted, fontSize: 9)),
    ])));
  }
}
