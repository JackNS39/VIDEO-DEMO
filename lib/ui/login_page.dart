import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';
import 'dashboard_page.dart';
import 'registrasi_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController(text: 'admin@grosirku.com');
  final _passC = TextEditingController(text: 'admin123');
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final sukses = await AppData.login(_emailC.text.trim(), _passC.text);
      if (!mounted) return;
      if (!sukses) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email atau password salah.'), backgroundColor: Colors.redAccent));
        return;
      }
      await showSuccessDialog(context, title: 'Login Berhasil', message: 'Selamat datang di dashboard GrosirKu.');
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withValues(alpha: 0.12))),
                    child: const Icon(Icons.inventory_2, color: AppColors.primary, size: 40),
                  ),
                  const SizedBox(height: 16),
                  const Text('GrosirKu', style: TextStyle(color: AppColors.primary, fontSize: 25, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 30),
                  GlassCard(
                    radius: 30,
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Welcome Back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        const Text('Access your wholesale dashboard', style: TextStyle(color: AppColors.muted, fontSize: 15)),
                        const SizedBox(height: 28),
                        AppTextField(
                          controller: _emailC,
                          label: 'Email Address',
                          hint: 'admin@grosirku.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Email tidak boleh kosong';
                            if (!value.contains('@')) return 'Format email belum benar';
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        AppTextField(
                          controller: _passC,
                          label: 'Password',
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscureText: _hidePassword,
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _hidePassword = !_hidePassword),
                            icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off, color: AppColors.muted),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Password tidak boleh kosong' : null,
                        ),
                        const SizedBox(height: 24),
                        GradientButton(text: _loading ? 'Authenticating...' : 'Sign In', icon: Icons.arrow_forward, loading: _loading, onPressed: _login),
                        const SizedBox(height: 24),
                        Center(
                          child: Wrap(alignment: WrapAlignment.center, children: [
                            const Text("Don't have an account? ", style: TextStyle(color: AppColors.muted)),
                            InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrasiPage())),
                              child: const Text('Request Access', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w800)),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('API: ${AppData.baseUrl}', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted.withValues(alpha: 0.65), fontSize: 11)),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
