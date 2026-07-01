import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../model/barang_model.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';
import '../widget/warning_dialog.dart';
import 'barang_form_page.dart';

class BarangDetailPage extends StatefulWidget {
  final String kodeBarang;
  const BarangDetailPage({super.key, required this.kodeBarang});

  @override
  State<BarangDetailPage> createState() => _BarangDetailPageState();
}

class _BarangDetailPageState extends State<BarangDetailPage> {
  BarangModel? get barang {
    final data = AppData.barangList.where((b) => b.kode == widget.kodeBarang);
    if (data.isEmpty) return null;
    return data.first;
  }

  Future<void> _edit(BarangModel item) async {
    final changed = await Navigator.push(context, MaterialPageRoute(builder: (_) => BarangFormPage(barang: item)));
    if (changed == true && mounted) {
      await AppData.fetchBarang();
      await AppData.fetchReport();
      setState(() {});
      Navigator.pop(context, true);
    }
  }

  Future<void> _hapus(BarangModel item) async {
    final yakin = await showWarningDialog(context, title: 'Hapus Data?', message: 'Barang "${item.nama}" akan dihapus dari database.');
    if (!yakin) return;
    final result = await AppData.hapusBarang(item.kode);
    if (!mounted) return;
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message), backgroundColor: Colors.redAccent));
      return;
    }
    await showSuccessDialog(context, title: 'Data Terhapus', message: result.message);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final item = barang;
    if (item == null) return const Scaffold(body: Center(child: Text('Barang tidak ditemukan.')));
    final statusColor = item.jumlah <= 0 ? AppColors.error : item.stokMenipis ? AppColors.tertiary : AppColors.secondary;

    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: CustomScrollView(slivers: [
            SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: 0.78), leading: IconButton(onPressed: () => Navigator.pop(context, true), icon: const Icon(Icons.arrow_back)), title: const Text('Detail Barang', style: TextStyle(fontWeight: FontWeight.w900))),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              sliver: SliverList(delegate: SliverChildListDelegate([
                ProductImage(imagePath: item.gambarUrl, height: 260, width: double.infinity, borderRadius: BorderRadius.circular(30)),
                const SizedBox(height: 18),
                GlassCard(radius: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(30), border: Border.all(color: statusColor.withValues(alpha: 0.45))), child: Text(item.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 14),
                  Text(item.nama, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  Text('SKU: ${item.kode}', style: const TextStyle(color: AppColors.muted, fontFamily: 'monospace')),
                  const SizedBox(height: 20),
                  _info(Icons.category, 'Kategori', item.kategori),
                  _info(Icons.dataset, 'Jumlah Stok', '${item.jumlah} pcs'),
                  _info(Icons.payments, 'Harga Satuan', _rupiah(item.harga)),
                  _info(Icons.location_on, 'Lokasi', item.lokasi),
                  _info(Icons.description, 'Keterangan', item.keterangan),
                  const SizedBox(height: 22),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(onPressed: () => _edit(item), icon: const Icon(Icons.edit), label: const Text('Edit'))),
                    const SizedBox(width: 12),
                    Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.redAccent), onPressed: () => _hapus(item), icon: const Icon(Icons.delete), label: const Text('Hapus'))),
                  ])
                ]))
              ])),
            )
          ]),
        )
      ]),
    );
  }

  Widget _info(IconData icon, String label, String value) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.secondary, size: 22), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)), const SizedBox(height: 2), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]))]));
  String _rupiah(int angka) => 'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\\d{1,3})(?=(\\d{3})+(?!\\d))'), (m) => '${m[1]}.')}';
}
