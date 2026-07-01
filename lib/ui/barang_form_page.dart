import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../helpers/app_data.dart';
import '../model/barang_model.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';

class BarangFormPage extends StatefulWidget {
  final BarangModel? barang;
  const BarangFormPage({super.key, this.barang});

  @override
  State<BarangFormPage> createState() => _BarangFormPageState();
}

class _BarangFormPageState extends State<BarangFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeC;
  late final TextEditingController _namaC;
  late final TextEditingController _kategoriC;
  late final TextEditingController _jumlahC;
  late final TextEditingController _hargaC;
  late final TextEditingController _lokasiC;
  late final TextEditingController _gambarC;
  late final TextEditingController _ketC;
  bool _loading = false;
  bool get isEdit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _kodeC = TextEditingController(text: b?.kode ?? '');
    _namaC = TextEditingController(text: b?.nama ?? '');
    _kategoriC = TextEditingController(text: b?.kategori ?? '');
    _jumlahC = TextEditingController(text: b?.jumlah.toString() ?? '');
    _hargaC = TextEditingController(text: b?.harga.toString() ?? '');
    _lokasiC = TextEditingController(text: b?.lokasi ?? '');
    _gambarC = TextEditingController(text: b?.gambarUrl ?? '');
    _ketC = TextEditingController(text: b?.keterangan ?? '');
  }

  @override
  void dispose() {
    _kodeC.dispose(); _namaC.dispose(); _kategoriC.dispose(); _jumlahC.dispose(); _hargaC.dispose(); _lokasiC.dispose(); _gambarC.dispose(); _ketC.dispose();
    super.dispose();
  }

  Future<void> _pilihGambar() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1200);
    if (pickedImage == null) return;
    setState(() => _gambarC.text = pickedImage.path);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final barang = BarangModel(
      kode: _kodeC.text.trim(),
      nama: _namaC.text.trim(),
      kategori: _kategoriC.text.trim(),
      jumlah: int.parse(_jumlahC.text.trim()),
      harga: int.parse(_hargaC.text.trim()),
      lokasi: _lokasiC.text.trim(),
      gambarUrl: _gambarC.text.trim().isEmpty ? 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=900' : _gambarC.text.trim(),
      keterangan: _ketC.text.trim(),
    );

    try {
      final result = isEdit ? await AppData.updateBarang(widget.barang!.kode, barang) : await AppData.tambahBarang(barang);
      if (!mounted) return;
      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message), backgroundColor: Colors.redAccent));
        return;
      }
      await showSuccessDialog(context, title: isEdit ? 'Data Berhasil Diubah' : 'Data Berhasil Disimpan', message: result.message);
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
    final title = isEdit ? 'Edit Barang' : 'Tambah Barang Baru';
    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: CustomScrollView(slivers: [
            SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: 0.78), leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)), title: const Text('GrosirKu', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900))),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
              sliver: SliverList(delegate: SliverChildListDelegate([
                const Text('DATABASE MYSQL', style: TextStyle(color: AppColors.secondary, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 22),
                GlassCard(radius: 26, child: Form(key: _formKey, child: Column(children: [
                  ProductImage(imagePath: _gambarC.text.trim(), width: double.infinity, height: 190, borderRadius: BorderRadius.circular(24)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: OutlinedButton.icon(onPressed: _pilihGambar, icon: const Icon(Icons.photo_library_outlined), label: const Text('Pilih Foto'))),
                    const SizedBox(width: 10),
                    Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => _gambarC.clear()), icon: const Icon(Icons.close), label: const Text('Hapus Foto'))),
                  ]),
                  const SizedBox(height: 20),
                  AppTextField(controller: _kodeC, label: 'Kode Barang / SKU', hint: 'BRG-005', icon: Icons.qr_code_2, validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Kode barang wajib diisi';
                    if (AppData.kodeBarangSudahAda(v.trim(), kodeLama: widget.barang?.kode)) return 'Kode barang sudah digunakan';
                    return null;
                  }),
                  const SizedBox(height: 16),
                  AppTextField(controller: _namaC, label: 'Nama Produk', hint: 'Masukkan nama barang', icon: Icons.inventory_2_outlined, validator: _wajib),
                  const SizedBox(height: 16),
                  AppTextField(controller: _kategoriC, label: 'Kategori', hint: 'Sembako / Material / Minuman', icon: Icons.category_outlined, validator: _wajib),
                  const SizedBox(height: 16),
                  AppTextField(controller: _jumlahC, label: 'Jumlah Stok', hint: '100', icon: Icons.dataset_outlined, keyboardType: TextInputType.number, validator: _angkaWajib),
                  const SizedBox(height: 16),
                  AppTextField(controller: _hargaC, label: 'Harga Satuan', hint: '125000', icon: Icons.payments_outlined, keyboardType: TextInputType.number, validator: _angkaWajib),
                  const SizedBox(height: 16),
                  AppTextField(controller: _lokasiC, label: 'Lokasi Gudang', hint: 'Gudang A - Rak 1', icon: Icons.location_on_outlined, validator: _wajib),
                  const SizedBox(height: 16),
                  AppTextField(controller: _gambarC, label: 'Foto Produk / URL Gambar', hint: 'Pilih galeri atau isi link gambar', icon: Icons.image_outlined, suffixIcon: IconButton(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh))),
                  const SizedBox(height: 16),
                  AppTextField(controller: _ketC, label: 'Deskripsi Produk', hint: 'Jelaskan spesifikasi barang', icon: Icons.description_outlined, maxLines: 4, validator: _wajib),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(child: OutlinedButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Batalkan'))),
                    const SizedBox(width: 12),
                    Expanded(child: GradientButton(text: isEdit ? 'Ubah Barang' : 'Simpan', icon: Icons.save, loading: _loading, onPressed: _simpan)),
                  ])
                ]))),
              ])),
            )
          ]),
        )
      ]),
    );
  }

  String? _wajib(String? value) => value == null || value.trim().isEmpty ? 'Field ini wajib diisi' : null;
  String? _angkaWajib(String? value) {
    if (value == null || value.trim().isEmpty) return 'Field ini wajib diisi';
    final angka = int.tryParse(value.trim());
    if (angka == null) return 'Harus berupa angka';
    if (angka < 0) return 'Angka tidak boleh negatif';
    return null;
  }
}
