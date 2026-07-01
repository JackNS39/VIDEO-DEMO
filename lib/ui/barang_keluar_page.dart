import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../model/barang_model.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';

class BarangKeluarPage extends StatefulWidget {
  const BarangKeluarPage({super.key});

  @override
  State<BarangKeluarPage> createState() => _BarangKeluarPageState();
}

class _BarangKeluarPageState extends State<BarangKeluarPage> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahC = TextEditingController();
  final _keteranganC = TextEditingController();
  BarangModel? _selectedBarang;
  bool _loading = false;

  @override
  void dispose() {
    _jumlahC.dispose();
    _keteranganC.dispose();
    super.dispose();
  }

  Future<void> _simpanBarangKeluar() async {
    if (!_formKey.currentState!.validate()) return;
    final barang = _selectedBarang;
    if (barang == null) return;

    setState(() => _loading = true);
    try {
      final result = await AppData.keluarkanBarang(kode: barang.kode, jumlahKeluar: int.parse(_jumlahC.text.trim()), keterangan: _keteranganC.text.trim());
      if (!mounted) return;
      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message), backgroundColor: Colors.redAccent));
        return;
      }
      await showSuccessDialog(context, title: 'Barang Keluar Berhasil', message: result.message);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal konek API: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataBarang = AppData.barangList;
    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: CustomScrollView(slivers: [
            SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: 0.78), leading: IconButton(onPressed: () => Navigator.pop(context, true), icon: const Icon(Icons.arrow_back)), title: const Text('Barang Keluar', style: TextStyle(fontWeight: FontWeight.w900))),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
              sliver: SliverList(delegate: SliverChildListDelegate([
                const Text('STOCK OUT', style: TextStyle(color: AppColors.secondary, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text('Catat Barang Keluar', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 22),
                if (dataBarang.isEmpty) const GlassCard(child: Text('Belum ada data barang.', style: TextStyle(color: AppColors.muted))) else GlassCard(radius: 28, child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Pilih Barang', style: TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<BarangModel>(
                    value: _selectedBarang,
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceHigh,
                    decoration: InputDecoration(filled: true, fillColor: AppColors.surface.withValues(alpha: 0.92), prefixIcon: const Icon(Icons.inventory_2_outlined, color: AppColors.outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(18))),
                    hint: const Text('Pilih barang'),
                    items: dataBarang.map((barang) => DropdownMenuItem(value: barang, child: Text('${barang.kode} - ${barang.nama} (${barang.jumlah} pcs)', overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (value) => setState(() => _selectedBarang = value),
                    validator: (value) => value == null ? 'Barang wajib dipilih' : null,
                  ),
                  const SizedBox(height: 18),
                  if (_selectedBarang != null) _selectedPreview(_selectedBarang!),
                  const SizedBox(height: 18),
                  AppTextField(controller: _jumlahC, label: 'Jumlah Keluar', hint: 'Contoh: 10', icon: Icons.call_made, keyboardType: TextInputType.number, validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Jumlah keluar wajib diisi';
                    final jumlah = int.tryParse(value.trim());
                    if (jumlah == null) return 'Jumlah harus angka';
                    if (jumlah <= 0) return 'Jumlah harus lebih dari 0';
                    if (_selectedBarang != null && jumlah > _selectedBarang!.jumlah) return 'Jumlah keluar melebihi stok tersedia';
                    return null;
                  }),
                  const SizedBox(height: 16),
                  AppTextField(controller: _keteranganC, label: 'Keterangan', hint: 'Contoh: penjualan / distribusi', icon: Icons.description_outlined, maxLines: 3),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(child: OutlinedButton(onPressed: _loading ? null : () => Navigator.pop(context, true), child: const Text('Batalkan'))),
                    const SizedBox(width: 12),
                    Expanded(child: GradientButton(text: 'Simpan', icon: Icons.save, loading: _loading, onPressed: _simpanBarangKeluar)),
                  ]),
                ]))),
              ])),
            )
          ]),
        )
      ]),
    );
  }

  Widget _selectedPreview(BarangModel barang) => GlassCard(radius: 20, padding: const EdgeInsets.all(12), child: Row(children: [
    ProductImage(imagePath: barang.gambarUrl, width: 64, height: 64, borderRadius: BorderRadius.circular(16)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(barang.nama, style: const TextStyle(fontWeight: FontWeight.w900)), Text(barang.lokasi, style: const TextStyle(color: AppColors.muted, fontSize: 12)), Text('Stok tersedia: ${barang.jumlah} pcs', style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w800))])),
  ]));
}
