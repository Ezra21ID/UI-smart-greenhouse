class AppStrings {
  const AppStrings._();

  static const String appName = 'Smart Greenhouse';
  static const String homeTitle = 'Smart Greenhouse \u{1F331}';
  static const String monitoringTitle = 'Monitoring Utama';
  static const String monitoringSubtitle =
      'Pantau kondisi greenhouse dan status aktuator secara real-time.';
  static const String homeStatusTitle = 'Status Aktuator';
  static const String homeSensorWaiting = 'MENUNGGU';
  static const String homeSensorCritical = 'KRITIS';
  static const String homeSensorNormal = 'NORMAL';
  static const String homeLastUpdatePrefix = 'Last update: ';
  static const String mqttOnline = 'Online';
  static const String mqttOffline = 'Offline';
  static const String snackReconnect = 'Koneksi terputus, mencoba reconnect...';
  static const String snackReconnectSuccess =
      'Koneksi MQTT tersambung kembali.';
  static const String snackSettingsSaved =
      'Konfigurasi MQTT disimpan dan koneksi diperbarui.';
  static const String snackSettingsFailed =
      'Gagal menghubungkan ke broker MQTT dengan konfigurasi baru.';
  static const String splashStatus = 'Menghubungkan ke broker MQTT...';
  static const String splashTimeout = 'Memuat dashboard...';
  static const String settingsTitle = 'Pengaturan MQTT';
  static const String settingsBrokerIp = 'IP Broker';
  static const String settingsPort = 'Port';
  static const String settingsSaveReconnect = 'Simpan & Reconnect';
  static const String settingsCancel = 'Batal';
  static const String settingsIpHelper = 'Masukkan alamat IPv4 broker MQTT';
  static const String settingsPortHelper = 'Port default MQTT adalah 1883';
  static const String settingsIpValidationEmpty =
      'IP broker tidak boleh kosong';
  static const String settingsIpValidationInvalid =
      'Format IP broker tidak valid';
  static const String settingsPortValidationEmpty = 'Port tidak boleh kosong';
  static const String settingsPortValidationInvalid =
      'Port harus berada di rentang 1-65535';
  static const String settingsActionLabel = 'Pengaturan MQTT';
  static const String historyTitle = 'Histori Sensor';
  static const String controlTitle = 'Kontrol Aktuator';
  static const String notificationTitle = 'Notifikasi';
  static const String notificationDeleteAll = 'Hapus Semua';
  static const String notificationEmptyTitle = 'Semua kondisi normal';
  static const String notificationEmptySubtitle =
      'Belum ada alert untuk filter ini. Sistem greenhouse saat ini berjalan dalam kondisi aman.';
  static const String mqttChannelId = 'greenhouse_alerts';
  static const String mqttChannelName = 'Greenhouse Alerts';
  static const String mqttChannelDescription =
      'Notifikasi kondisi kritis smart greenhouse';
  static const String criticalNotificationTitle = 'Peringatan Smart Greenhouse';
  static const String actuatorFanLabel = 'Kipas';
  static const String actuatorPumpLabel = 'Pompa Air';
  static const String actuatorLampLabel = 'Lampu LED';
  static const String actuatorModeAuto = 'AUTO';
  static const String actuatorModeManual = 'MANUAL';
  static const String actuatorStatusActive = 'AKTIF';
  static const String actuatorStatusInactive = 'MATI';
  static const String actuatorAutoDescription =
      'Dikendalikan otomatis oleh sistem';
  static const String actuatorReasonPrefix = 'Alasan: ';
  static const String actuatorReasonMqtt = 'Status diterima dari MQTT';
  static const String actuatorReasonManual = 'Toggle manual dari aplikasi';
  static const String actuatorModeChangedPrefix = 'Mode diubah ke ';
  static const String actuatorConfirmManualTitle = 'Pindah ke Mode Manual?';
  static const String actuatorConfirmManualBody =
      'Saat mode manual aktif, aktuator tidak lagi mengikuti kontrol otomatis sistem sampai Anda mengubahnya kembali.';
  static const String deleteAllAlertTitle = 'Hapus Semua Alert?';
  static const String deleteAllAlertBody =
      'Semua notifikasi akan dihapus dari histori alert. Tindakan ini tidak dapat dibatalkan.';
  static const String dialogContinue = 'Lanjutkan';
  static const String dialogDelete = 'Hapus';
  static const String dialogClose = 'Batal';
  static const String bottomNavHome = 'Home';
  static const String bottomNavControl = 'Kontrol';
  static const String bottomNavHistory = 'Histori';
  static const String bottomNavNotification = 'Notifikasi';
  static const String filterAll = 'Semua';
  static const String filterCritical = 'Kritis';
  static const String filterWarning = 'Peringatan';
  static const String todayLabel = 'Hari ini';
  static const String noDataTitle = 'Belum ada data';
  static const String noDataSubtitle =
      'Data sensor untuk periode ini belum tersimpan. Tunggu data baru masuk lalu buka histori lagi.';
  static const String thresholdSystemTitle = 'Batas Otomatis Sistem';
  static const String thresholdFan = 'Fan aktif jika > 35°C';
  static const String thresholdPump = 'Pompa aktif jika < 40%';
  static const String thresholdLamp = 'Lampu aktif jika < 300 lux';
  static const String summaryHighest = 'Tertinggi';
  static const String summaryLowest = 'Terendah';
  static const String summaryAverage = 'Rata-rata';
  static const String alertParameterTemperature = 'suhu';
  static const String alertParameterSoil = 'kelembaban_tanah';
  static const String alertParameterLight = 'cahaya';
}
