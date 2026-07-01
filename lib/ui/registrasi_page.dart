import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();
  bool _hidePass = true;
  bool _terms = false;
  bool _loading = false;

  @override
  void dispose() {
    _namaC.dispose(); _emailC.dispose(); _passC.dispose(); _confirmC.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_terms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Centang persetujuan terlebih dahulu.')));
      return;
    }
    setState(() => _loading = true);
    try {
      final result = await AppData.register(nama: _namaC.text.trim(), email: _emailC.text.trim(), password: _passC.text);
      if (!mounted) return;
      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message), backgroundColor: Colors.redAccent));
        return;
      }
      await showSuccessDialog(context, title: 'Registrasi Berhasil', message: 'Akun berhasil dibuat dan tersimpan ke database.');
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashboardPage()), (_) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal konek API: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: GlassCard(
                radius: 32,
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(children: [
                    Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.warehouse, color: AppColors.primary, size: 48)),
                    const SizedBox(height: 14),
                    const Text('GrosirKu', style: TextStyle(color: AppColors.primary, fontSize: 24, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 26),
                    AppTextField(controller: _namaC, label: 'Nama Lengkap', hint: 'Masukkan nama lengkap Anda', icon: Icons.person_outline, validator: (v) => v == null || v.trim().isEmpty ? 'Nama tidak boleh kosong' : null),
                    const SizedBox(height: 16),
                    AppTextField(controller: _emailC, label: 'Email Bisnis', hint: 'contoh@bisnis.com', icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email tidak boleh kosong';
                      if (!v.contains('@')) return 'Format email tidak valid';
                      return null;
                    }),
                    const SizedBox(height: 16),
                    AppTextField(controller: _passC, label: 'Password', hint: '••••••••', icon: Icons.lock_outline, obscureText: _hidePass, suffixIcon: IconButton(onPressed: () => setState(() => _hidePass = !_hidePass), icon: Icon(_hidePass ? Icons.visibility : Icons.visibility_off)), validator: (v) {
                      if (v == null || v.isEmpty) return 'Password tidak boleh kosong';
                      if (v.length < 6) return 'Password minimal 6 karakter';
                      return null;
                    }),
                    const SizedBox(height: 16),
                    AppTextField(controller: _confirmC, label: 'Konfirmasi Password', hint: '••••••••', icon: Icons.lock_reset, obscureText: true, validator: (v) {
                      if (v == null || v.isEmpty) return 'Konfirmasi password tidak boleh kosong';
                      if (v != _passC.text) return 'Password tidak cocok';
                      return null;
                    }),
                    CheckboxListTile(value: _terms, onChanged: (v) => setState(() => _terms = v ?? false), activeColor: AppColors.secondary, title: const Text('Saya menyetujui Syarat & Ketentuan GrosirKu.', style: TextStyle(color: AppColors.muted, fontSize: 12))),
                    const SizedBox(height: 12),
                    GradientButton(text: 'Daftar Akun Sekarang', icon: Icons.person_add_alt_1, loading: _loading, onPressed: _register),
                    const SizedBox(height: 20),
                    InkWell(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Sudah punya akun? Masuk di sini', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w800))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
