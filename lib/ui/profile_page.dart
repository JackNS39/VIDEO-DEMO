import 'package:flutter/material.dart';
import '../helpers/app_data.dart';
import '../widget/success_dialog.dart';
import '../widget/ui_components.dart';
import 'barang_page.dart';
import 'dashboard_page.dart';
import 'login_page.dart';
import 'report_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await AppData.logout();
    if (!context.mounted) return;
    await showSuccessDialog(context, title: 'Logout Berhasil', message: 'Kamu sudah keluar dari aplikasi GrosirKu.');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final nama = AppData.currentUserName ?? 'Admin User';
    final email = AppData.currentUserEmail ?? 'admin@grosirku.com';
    final totalBarang = AppData.barangList.length;
    final totalStok = AppData.barangList.fold<int>(0, (sum, item) => sum + item.jumlah);

    return Scaffold(
      body: Stack(children: [
        const BackgroundBlobs(),
        SafeArea(
          child: CustomScrollView(slivers: [
            SliverAppBar(pinned: true, backgroundColor: AppColors.background.withValues(alpha: 0.78), leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)), title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w900))),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
              sliver: SliverList(delegate: SliverChildListDelegate([
                GlassCard(radius: 30, child: Column(children: [
                  Container(width: 96, height: 96, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [AppColors.primaryContainer, AppColors.secondary]), boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.28), blurRadius: 28, offset: const Offset(0, 12))]), child: const Icon(Icons.person, color: Colors.white, size: 54)),
                  const SizedBox(height: 18),
                  Text(nama, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(email, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 20),
                  Row(children: [Expanded(child: _smallStat('Total Barang', '$totalBarang', Icons.inventory_2)), const SizedBox(width: 12), Expanded(child: _smallStat('Total Stok', '$totalStok', Icons.dataset))]),
                ])),
                const SizedBox(height: 20),
                _infoTile(Icons.badge_outlined, 'Nama Lengkap', nama),
                _infoTile(Icons.mail_outline, 'Email', email),
                _infoTile(Icons.verified_user_outlined, 'Role', 'Admin Inventory'),
                _infoTile(Icons.cloud_done_outlined, 'Database', 'MySQL Laragon API'),
                const SizedBox(height: 22),
                FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.redAccent, minimumSize: const Size(double.infinity, 54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), onPressed: () => _logout(context), icon: const Icon(Icons.logout), label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w900))),
              ])),
            )
          ]),
        )
      ]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface.withValues(alpha: 0.95),
        selectedIndex: 3,
        indicatorColor: AppColors.primaryContainer.withValues(alpha: 0.25),
        onDestinationSelected: (index) {
          if (index == 0) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
          if (index == 1) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BarangPage()));
          if (index == 2) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ReportPage()));
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Inventory'),
          NavigationDestination(icon: Icon(Icons.analytics_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _smallStat(String label, String value, IconData icon) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.08))), child: Column(children: [Icon(icon, color: AppColors.secondary), const SizedBox(height: 8), Text(value, style: const TextStyle(fontSize: 22, color: AppColors.primary, fontWeight: FontWeight.w900)), Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 11))]));
  Widget _infoTile(IconData icon, String title, String value) => Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(padding: const EdgeInsets.all(14), radius: 18, child: Row(children: [Icon(icon, color: AppColors.secondary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 12)), const SizedBox(height: 2), Text(value, style: const TextStyle(fontWeight: FontWeight.w800))]))])));
}
