// ignore_for_file: constant_identifier_names

class MqttConstants {
  const MqttConstants._();

  /// Default broker MQTT.
  /// Dapat diubah dari settings aplikasi dan disimpan ke SharedPreferences.
  static const String BROKER_HOST = '192.168.1.100';

  /// Port default MQTT broker.
  static const int BROKER_PORT = 1883;

  /// Client ID untuk aplikasi Flutter.
  static const String CLIENT_ID = 'flutter_greenhouse_app';

  /// Key SharedPreferences untuk IP broker.
  static const String PREF_BROKER_HOST = 'pref_mqtt_broker_host';

  /// Key SharedPreferences untuk port broker.
  static const String PREF_BROKER_PORT = 'pref_mqtt_broker_port';

  /// Key map stream untuk nama topic MQTT.
  static const String MESSAGE_KEY_TOPIC = 'topic';

  /// Key map stream untuk payload MQTT.
  static const String MESSAGE_KEY_PAYLOAD = 'message';

  /// Topic suhu dari ESP32 ke Flutter.
  /// Payload yang diharapkan: angka string, contoh `32.5`
  static const String TOPIC_SUHU = 'greenhouse/sensor/suhu';

  /// Topic kelembaban udara dari ESP32 ke Flutter.
  /// Payload yang diharapkan: angka string, contoh `76.3`
  static const String TOPIC_KELEMBABAN =
      'greenhouse/sensor/kelembaban';

  /// Topic kelembaban tanah dari ESP32 ke Flutter.
  /// Payload yang diharapkan: angka string, contoh `41.8`
  static const String TOPIC_TANAH = 'greenhouse/sensor/tanah';

  /// Topic intensitas cahaya dari ESP32 ke Flutter.
  /// Payload yang diharapkan: angka string, contoh `512`
  static const String TOPIC_CAHAYA = 'greenhouse/sensor/cahaya';

  /// Topic status kipas dari ESP32 ke Flutter.
  /// Payload yang diharapkan: `ON` atau `OFF`
  static const String TOPIC_STATUS_KIPAS =
      'greenhouse/aktuator/kipas/status';

  /// Topic status pompa dari ESP32 ke Flutter.
  /// Payload yang diharapkan: `ON` atau `OFF`
  static const String TOPIC_STATUS_POMPA =
      'greenhouse/aktuator/pompa/status';

  /// Topic status lampu dari ESP32 ke Flutter.
  /// Payload yang diharapkan: `ON` atau `OFF`
  static const String TOPIC_STATUS_LAMPU =
      'greenhouse/aktuator/lampu/status';

  /// Topic command manual kipas dari Flutter ke ESP32.
  /// Payload yang dikirim: `ON` atau `OFF`
  static const String TOPIC_CMD_KIPAS = 'greenhouse/aktuator/kipas/cmd';

  /// Topic command manual pompa dari Flutter ke ESP32.
  /// Payload yang dikirim: `ON` atau `OFF`
  static const String TOPIC_CMD_POMPA = 'greenhouse/aktuator/pompa/cmd';

  /// Topic command manual lampu dari Flutter ke ESP32.
  /// Payload yang dikirim: `ON` atau `OFF`
  static const String TOPIC_CMD_LAMPU = 'greenhouse/aktuator/lampu/cmd';

  /// Topic mode kipas dari Flutter ke ESP32.
  /// Payload yang dikirim: `AUTO` atau `MANUAL`
  static const String TOPIC_MODE_KIPAS = 'greenhouse/mode/kipas';

  /// Topic mode pompa dari Flutter ke ESP32.
  /// Payload yang dikirim: `AUTO` atau `MANUAL`
  static const String TOPIC_MODE_POMPA = 'greenhouse/mode/pompa';

  /// Topic mode lampu dari Flutter ke ESP32.
  /// Payload yang dikirim: `AUTO` atau `MANUAL`
  static const String TOPIC_MODE_LAMPU = 'greenhouse/mode/lampu';

  /// Semua topic yang otomatis di-subscribe saat Flutter terkoneksi ke broker.
  static const List<String> SUBSCRIBE_TOPICS = <String>[
    TOPIC_SUHU,
    TOPIC_KELEMBABAN,
    TOPIC_TANAH,
    TOPIC_CAHAYA,
    TOPIC_STATUS_KIPAS,
    TOPIC_STATUS_POMPA,
    TOPIC_STATUS_LAMPU,
  ];
}
