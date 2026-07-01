import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../widget/ui_components.dart';
import 'barang_page.dart';
import 'dashboard_page.dart';
import 'profile_page.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      await AppData.fetchReport();
      await AppData.fetchBarang();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logMingguIni = AppData.logMingguIni();
    final analisis = AppData.analisisMingguan();
    final maxChart = analisis.values.expand((item) => [item['masuk'] ?? 0, item['keluar'] ?? 0]).fold<int>(0, (max, value) => value > max ? value : max);

    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(slivers: [
              SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: 0.78), leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)), title: const Text('Laporan Inventory', style: TextStyle(fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: _refresh, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh))]),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  const Text('REPORT MYSQL', style: TextStyle(color: AppColors.secondary, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text('Analisis Stok Mingguan', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 22),
                  GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.18, children: [
                    _reportCard(Icons.call_received, 'Masuk Minggu Ini', '${AppData.totalMasukReport}', AppColors.primary),
                    _reportCard(Icons.call_made, 'Keluar Minggu Ini', '${AppData.totalKeluarReport}', AppColors.secondary),
                    _reportCard(Icons.inventory_2, 'Total Barang', '${AppData.totalBarangReport}', AppColors.primary),
                    _reportCard(Icons.dataset, 'Total Stok', '${AppData.totalStokReport}', AppColors.secondary),
                    _reportCard(Icons.warning_amber_rounded, 'Stok Menipis', '${AppData.stokMenipisReport}', AppColors.tertiary),
                    _reportCard(Icons.remove_shopping_cart, 'Stok Habis', '${AppData.stokHabisReport}', AppColors.error),
                  ]),
                  const SizedBox(height: 18),
                  GlassCard(radius: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Grafik Masuk & Keluar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 20),
                    SizedBox(height: 190, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      _ChartDay(day: 'Sen', masuk: analisis[1]!['masuk']!, keluar: analisis[1]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Sel', masuk: analisis[2]!['masuk']!, keluar: analisis[2]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Rab', masuk: analisis[3]!['masuk']!, keluar: analisis[3]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Kam', masuk: analisis[4]!['masuk']!, keluar: analisis[4]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Jum', masuk: analisis[5]!['masuk']!, keluar: analisis[5]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Sab', masuk: analisis[6]!['masuk']!, keluar: analisis[6]!['keluar']!, maxValue: maxChart),
                      _ChartDay(day: 'Min', masuk: analisis[7]!['masuk']!, keluar: analisis[7]!['keluar']!, maxValue: maxChart),
                    ])),
                  ])),
                  const SizedBox(height: 18),
                  GlassCard(radius: 24, child: Row(children: [
                    Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.secondary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.payments_outlined, color: AppColors.secondary, size: 34)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total Nilai Barang', style: TextStyle(color: AppColors.muted)), const SizedBox(height: 4), Text(_rupiah(AppData.totalNilaiReport), style: const TextStyle(fontSize: 20, color: AppColors.primary, fontWeight: FontWeight.w900))])),
                  ])),
                  const SizedBox(height: 22),
                  const Text('Riwayat Aktivitas Minggu Ini', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  if (logMingguIni.isEmpty) const GlassCard(child: Text('Belum ada aktivitas stok minggu ini.', style: TextStyle(color: AppColors.muted))) else ...logMingguIni.map((log) => Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(padding: const EdgeInsets.all(14), radius: 18, child: Row(children: [
                    Icon(log.isMasuk ? Icons.call_received : Icons.call_made, color: log.isMasuk ? AppColors.primary : AppColors.secondary),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(log.namaBarang, style: const TextStyle(fontWeight: FontWeight.w900)), Text('${log.labelJenis} • ${_tanggal(log.tanggal)}', style: const TextStyle(color: AppColors.muted, fontSize: 12)), Text(log.keterangan, style: TextStyle(color: AppColors.muted.withValues(alpha: 0.78), fontSize: 11))])),
                    Text('${log.jumlah} pcs', style: TextStyle(color: log.isMasuk ? AppColors.primary : AppColors.secondary, fontWeight: FontWeight.w900)),
                  ])))),
                ])),
              )
            ]),
          ),
        )
      ]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface.withValues(alpha: 0.95),
        selectedIndex: 2,
        indicatorColor: AppColors.primaryContainer.withValues(alpha: 0.25),
        onDestinationSelected: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BarangPage()));
          if (index == 3) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _reportCard(IconData icon, String title, String value, Color color) => GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 30), const Spacer(), Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 12)), Text(value, style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.w900))]));
  static String _rupiah(int angka) => 'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\\d{1,3})(?=(\\d{3})+(?!\\d))'), (m) => '${m[1]}.')}';
  static String _tanggal(DateTime tanggal) => '${tanggal.day.toString().padLeft(2, '0')}/${tanggal.month.toString().padLeft(2, '0')}/${tanggal.year} ${tanggal.hour.toString().padLeft(2, '0')}:${tanggal.minute.toString().padLeft(2, '0')}';
}

class _ChartDay extends StatelessWidget {
  final String day;
  final int masuk;
  final int keluar;
  final int maxValue;
  const _ChartDay({required this.day, required this.masuk, required this.keluar, required this.maxValue});
  double _height(int value) {
    if (maxValue <= 0 || value <= 0) return 8;
    final hasil = (value / maxValue) * 130;
    return hasil < 8 ? 8 : hasil;
  }
  @override
  Widget build(BuildContext context) => Expanded(child: Tooltip(message: '$day\\nMasuk: $masuk pcs\\nKeluar: $keluar pcs', child: Column(children: [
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
