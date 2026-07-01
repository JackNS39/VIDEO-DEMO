import 'package:flutter/material.dart';
import 'helpers/app_data.dart';
import 'ui/dashboard_page.dart';
import 'ui/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppData.init();
  runApp(const GrosirKuApp());
}

class GrosirKuApp extends StatelessWidget {
  const GrosirKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrosirKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
      ),
      home: AppData.isLoggedIn ? const DashboardPage() : const LoginPage(),
    );
  }
}
