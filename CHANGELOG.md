# CHANGELOG - Smart Greenhouse Flutter App

## [TAHAP-1] - Inisialisasi Project
- Struktur folder dibuat
- Dependencies ditambahkan ke pubspec.yaml
- File CHANGELOG.md dibuat

## [TAHAP-2] - Model Data & Database
- Model sensor_data, aktuator_log, alert_log dibuat
- DatabaseHelper dengan SQLite selesai
- app_constants.dart diisi threshold dan warna

## [TAHAP-3] - MQTT Service
- mqtt_constants.dart diisi semua topic
- MqttService dengan connect, publish, subscribe, stream selesai
- Auto-reconnect dan retry logic ditambahkan

## [TAHAP-4] - Provider State Management
- SensorProvider dengan MQTT listener dan SQLite auto-save
- AktuatorProvider dengan mode AUTO/MANUAL
- main.dart dengan MultiProvider dan routing

## [TAHAP-5] - Screen Home
- Kartu 4 sensor dengan indikator warna threshold
- Status aktuator mini di bagian bawah
- Bottom navigation bar

## [TAHAP-6] - Screen Kontrol
- Toggle AUTO/MANUAL per aktuator
- Tombol ON/OFF untuk mode manual
- Info threshold sistem

## [TAHAP-7] - Screen Histori
- LineChart per sensor dengan fl_chart
- Filter waktu 1/6/24 jam
- Garis threshold dan summary statistik

## [TAHAP-8] - Screen Notifikasi
- List alert dengan filter level
- Swipe to dismiss dan hapus semua
- Badge jumlah alert di bottom nav

## [TAHAP-9] - Integrasi Final
- SplashScreen dengan koneksi MQTT
- Settings IP broker via SharedPreferences
- Local notification untuk kondisi kritis
- Error handling dan cleanup

## [TAHAP-10] - Dokumentasi & Final
- README.md lengkap
- Dokumentasi topic MQTT untuk ESP32
- Project siap digunakan
