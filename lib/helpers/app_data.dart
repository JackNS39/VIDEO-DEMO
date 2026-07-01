import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/barang_model.dart';
import '../model/stok_log_model.dart';

class AppColors {
  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF1D2027);
  static const Color surfaceHigh = Color(0xFF272A31);
  static const Color surfaceHighest = Color(0xFF32353C);
  static const Color primary = Color(0xFFADC6FF);
  static const Color primaryContainer = Color(0xFF4D8EFF);
  static const Color secondary = Color(0xFF4CD7F6);
  static const Color secondaryContainer = Color(0xFF03B5D3);
  static const Color tertiary = Color(0xFFFFB786);
  static const Color text = Color(0xFFE1E2EC);
  static const Color muted = Color(0xFFC2C6D6);
  static const Color outline = Color(0xFF8C909F);
  static const Color error = Color(0xFFFFB4AB);
}

class UserAccount {
  final String nama;
  final String email;
  final String password;

  UserAccount({
    required this.nama,
    required this.email,
    required this.password,
  });
}

class ApiResult {
  final bool success;
  final String message;

  ApiResult({required this.success, required this.message});
}

class AppData {
  static const String baseUrl = 'http://10.46.76.154/grosirku_api';

  static SharedPreferences? _prefs;
  static String? currentUserEmail;
  static String? currentUserName;

  static final List<BarangModel> barangList = [];
  static final List<StokLogModel> stokLogList = [];

  static int totalBarangReport = 0;
  static int totalStokReport = 0;
  static int totalNilaiReport = 0;
  static int stokMenipisReport = 0;
  static int stokHabisReport = 0;
  static int totalMasukReport = 0;
  static int totalKeluarReport = 0;

  static Map<int, Map<String, int>> _analisisReport = {
    1: {'masuk': 0, 'keluar': 0},
    2: {'masuk': 0, 'keluar': 0},
    3: {'masuk': 0, 'keluar': 0},
    4: {'masuk': 0, 'keluar': 0},
    5: {'masuk': 0, 'keluar': 0},
    6: {'masuk': 0, 'keluar': 0},
    7: {'masuk': 0, 'keluar': 0},
  };

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    currentUserEmail = _prefs?.getString('email');
    currentUserName = _prefs?.getString('nama');

    if (currentUserEmail != null) {
      await fetchBarang();
      await fetchReport();
    }
  }

  static bool get isLoggedIn => currentUserEmail != null;

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, String> body,
  ) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.post(url, body: body).timeout(
          const Duration(seconds: 10),
        );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> _get(
    String endpoint,
    Map<String, String> params,
  ) async {
    final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: params);
    final response = await http.get(url).timeout(
          const Duration(seconds: 10),
        );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<bool> login(String email, String password) async {
    final data = await _post('login.php', {
      'email': email.trim(),
      'password': password,
    });

    if (data['success'] != true) return false;

    final user = data['data'] ?? {};
    currentUserEmail = user['email']?.toString() ?? email.trim();
    currentUserName = user['nama']?.toString() ?? 'User';

    await _prefs?.setString('email', currentUserEmail!);
    await _prefs?.setString('nama', currentUserName!);

    await fetchBarang();
    await fetchReport();

    return true;
  }

  static Future<ApiResult> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    final data = await _post('register.php', {
      'nama': nama.trim(),
      'email': email.trim(),
      'password': password,
    });

    if (data['success'] != true) {
      return ApiResult(
        success: false,
        message: data['message']?.toString() ?? 'Registrasi gagal',
      );
    }

    final user = data['data'] ?? {};
    currentUserEmail = user['email']?.toString() ?? email.trim();
    currentUserName = user['nama']?.toString() ?? nama.trim();

    await _prefs?.setString('email', currentUserEmail!);
    await _prefs?.setString('nama', currentUserName!);

    barangList.clear();
    stokLogList.clear();

    return ApiResult(success: true, message: 'Registrasi berhasil');
  }

  static Future<void> logout() async {
    currentUserEmail = null;
    currentUserName = null;
    barangList.clear();
    stokLogList.clear();
    await _prefs?.remove('email');
    await _prefs?.remove('nama');
  }

  static Future<void> fetchBarang() async {
    final email = currentUserEmail;
    if (email == null) return;

    final data = await _get('get_barang.php', {'user_email': email});
    if (data['success'] == true) {
      final list = data['data'] as List<dynamic>? ?? [];
      barangList
        ..clear()
        ..addAll(list.map((e) => BarangModel.fromJson(e)));
    }
  }

  static Future<void> fetchReport() async {
    final email = currentUserEmail;
    if (email == null) return;

    final data = await _get('get_report.php', {'user_email': email});
    if (data['success'] != true) return;

    final summary = data['summary'] ?? {};
    totalBarangReport = int.tryParse(summary['total_barang'].toString()) ?? 0;
    totalStokReport = int.tryParse(summary['total_stok'].toString()) ?? 0;
    totalNilaiReport = int.tryParse(summary['total_nilai'].toString()) ?? 0;
    stokMenipisReport = int.tryParse(summary['stok_menipis'].toString()) ?? 0;
    stokHabisReport = int.tryParse(summary['stok_habis'].toString()) ?? 0;
    totalMasukReport =
        int.tryParse(summary['total_masuk_minggu_ini'].toString()) ?? 0;
    totalKeluarReport =
        int.tryParse(summary['total_keluar_minggu_ini'].toString()) ?? 0;

    final rawAnalisis = data['analisis_mingguan'] as Map<String, dynamic>? ?? {};
    final hasil = <int, Map<String, int>>{};
    for (int i = 1; i <= 7; i++) {
      final row = rawAnalisis['$i'] ?? {};
      hasil[i] = {
        'masuk': int.tryParse(row['masuk'].toString()) ?? 0,
        'keluar': int.tryParse(row['keluar'].toString()) ?? 0,
      };
    }
    _analisisReport = hasil;

    final logs = data['logs'] as List<dynamic>? ?? [];
    stokLogList
      ..clear()
      ..addAll(logs.map((e) => StokLogModel.fromJson(e)));
  }

  static bool kodeBarangSudahAda(String kode, {String? kodeLama}) {
    return barangList.any((barang) {
      final samaDenganKodeLama = kodeLama != null && barang.kode == kodeLama;
      return !samaDenganKodeLama &&
          barang.kode.toLowerCase() == kode.toLowerCase();
    });
  }

  static Future<ApiResult> tambahBarang(BarangModel barang) async {
    final email = currentUserEmail;
    if (email == null) {
      return ApiResult(success: false, message: 'User belum login');
    }

    final data = await _post('tambah_barang.php', {
      'user_email': email,
      'kode': barang.kode,
      'nama': barang.nama,
      'kategori': barang.kategori,
      'jumlah': barang.jumlah.toString(),
      'harga': barang.harga.toString(),
      'lokasi': barang.lokasi,
      'gambar_url': barang.gambarUrl,
      'keterangan': barang.keterangan,
    });

    final success = data['success'] == true;
    if (success) {
      await fetchBarang();
      await fetchReport();
    }

    return ApiResult(
      success: success,
      message: data['message']?.toString() ?? '',
    );
  }

  static Future<ApiResult> updateBarang(
    String kodeLama,
    BarangModel barang,
  ) async {
    final email = currentUserEmail;
    if (email == null) {
      return ApiResult(success: false, message: 'User belum login');
    }

    final data = await _post('edit_barang.php', {
      'user_email': email,
      'kode_lama': kodeLama,
      'kode': barang.kode,
      'nama': barang.nama,
      'kategori': barang.kategori,
      'jumlah': barang.jumlah.toString(),
      'harga': barang.harga.toString(),
      'lokasi': barang.lokasi,
      'gambar_url': barang.gambarUrl,
      'keterangan': barang.keterangan,
    });

    final success = data['success'] == true;
    if (success) {
      await fetchBarang();
      await fetchReport();
    }

    return ApiResult(
      success: success,
      message: data['message']?.toString() ?? '',
    );
  }

  static Future<ApiResult> hapusBarang(String kode) async {
    final email = currentUserEmail;
    if (email == null) {
      return ApiResult(success: false, message: 'User belum login');
    }

    final data = await _post('hapus_barang.php', {
      'user_email': email,
      'kode': kode,
    });

    final success = data['success'] == true;
    if (success) {
      await fetchBarang();
      await fetchReport();
    }

    return ApiResult(
      success: success,
      message: data['message']?.toString() ?? '',
    );
  }

  static Future<ApiResult> keluarkanBarang({
    required String kode,
    required int jumlahKeluar,
    required String keterangan,
  }) async {
    final email = currentUserEmail;
    if (email == null) {
      return ApiResult(success: false, message: 'User belum login');
    }

    final data = await _post('barang_keluar.php', {
      'user_email': email,
      'kode': kode,
      'jumlah_keluar': jumlahKeluar.toString(),
      'keterangan': keterangan,
    });

    final success = data['success'] == true;
    if (success) {
      await fetchBarang();
      await fetchReport();
    }

    return ApiResult(
      success: success,
      message: data['message']?.toString() ?? '',
    );
  }

  static List<StokLogModel> logMingguIni() => stokLogList;

  static Map<int, Map<String, int>> analisisMingguan() => _analisisReport;

  static int totalStokMasukMingguIni() => totalMasukReport;

  static int totalStokKeluarMingguIni() => totalKeluarReport;
}
