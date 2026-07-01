VERSI FLUTTER GROSIRKU TERHUBUNG KE LARAGON API

Base URL yang dipakai:
http://192.168.1.66/grosirku_api

Cara pakai:
1. Pastikan Laragon Start All.
2. Pastikan test API berhasil:
   http://localhost/grosirku_api/test_api.php
3. Pastikan HP dan laptop satu WiFi.
4. Extract ZIP ini.
5. Copy dan replace:
   - lib/
   - pubspec.yaml
6. Jalankan:
   flutter clean
   flutter pub get
   flutter create .
   del test\widget_test.dart
   flutter run -d cb249e0f

PENTING:
Jika nanti IP laptop berubah, edit file:
lib/helpers/app_data.dart

Ubah:
static const String baseUrl = 'http://192.168.1.66/grosirku_api';

menjadi IP terbaru laptop.
