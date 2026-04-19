import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/mqtt_constants.dart';
import '../core/database/database_helper.dart';
import '../core/services/mqtt_service.dart';
import '../core/services/notification_service.dart';
import '../models/alert_log.dart';
import '../models/sensor_data.dart';

class SensorProvider extends ChangeNotifier {
  SensorProvider({
    MqttService? mqttService,
    DatabaseHelper? databaseHelper,
    NotificationService? notificationService,
  }) : _mqttService = mqttService ?? MqttService(),
       _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
       _notificationService =
           notificationService ?? NotificationService.instance;

  final MqttService _mqttService;
  final DatabaseHelper _databaseHelper;
  final NotificationService _notificationService;

  final Set<String> _activeCriticalNotifications = <String>{};

  StreamSubscription<Map<String, String>>? _messageSubscription;
  StreamSubscription<MqttConnectionEvent>? _connectionSubscription;

  bool _isInitialized = false;
  bool _hasSuhu = false;
  bool _hasTanah = false;
  bool _hasCahaya = false;

  double _suhu = 0;
  double _kelembaban = 0;
  double _tanah = 0;
  double _cahaya = 0;
  bool _isConnected = false;
  DateTime? _lastUpdate;
  List<SensorData> _historySensor = <SensorData>[];

  double get suhu => _suhu;
  double get kelembaban => _kelembaban;
  double get tanah => _tanah;
  double get cahaya => _cahaya;
  bool get isConnected => _isConnected;
  DateTime? get lastUpdate => _lastUpdate;
  bool get hasSuhu => _hasSuhu;
  bool get hasKelembaban => _lastUpdate != null;
  bool get hasTanah => _hasTanah;
  bool get hasCahaya => _hasCahaya;
  List<SensorData> get historySensor =>
      List<SensorData>.unmodifiable(_historySensor);

  Future<bool> initMqtt({bool forceReconnect = false}) async {
    if (!_isInitialized) {
      _attachMqttListeners();
      _isInitialized = true;
    }

    _isConnected = await _mqttService.connect(forceReconnect: forceReconnect);
    notifyListeners();
    return _isConnected;
  }

  Future<MqttConfig> loadMqttConfig() => _mqttService.loadConfig();

  Future<bool> saveMqttConfig({required String host, required int port}) async {
    final bool connected = await _mqttService.reconnectWithConfig(
      host: host,
      port: port,
    );
    _isConnected = connected;
    notifyListeners();
    return connected;
  }

  void _attachMqttListeners() {
    _messageSubscription = _mqttService.messageStream.listen((
      Map<String, String> payload,
    ) async {
      final String? topic = payload[MqttConstants.MESSAGE_KEY_TOPIC];
      final String? message = payload[MqttConstants.MESSAGE_KEY_PAYLOAD];

      if (topic == null || message == null) {
        return;
      }

      await _onMessageReceived(topic, message);
    });

    _connectionSubscription = _mqttService.connectionStream.listen((
      MqttConnectionEvent event,
    ) {
      _isConnected = event.isConnected;
      notifyListeners();
    });
  }

  Future<void> _onMessageReceived(String topic, String value) async {
    final double? parsedValue = double.tryParse(value);

    if (parsedValue == null) {
      return;
    }

    bool isSensorTopic = true;

    switch (topic) {
      case MqttConstants.TOPIC_SUHU:
        _suhu = parsedValue;
        _hasSuhu = true;
        break;
      case MqttConstants.TOPIC_KELEMBABAN:
        _kelembaban = parsedValue;
        break;
      case MqttConstants.TOPIC_TANAH:
        _tanah = parsedValue;
        _hasTanah = true;
        break;
      case MqttConstants.TOPIC_CAHAYA:
        _cahaya = parsedValue;
        _hasCahaya = true;
        break;
      default:
        isSensorTopic = false;
        break;
    }

    if (!isSensorTopic) {
      return;
    }

    final DateTime timestamp = DateTime.now();
    final SensorData sensorData = SensorData(
      suhu: _suhu,
      kelembaban_udara: _kelembaban,
      kelembaban_tanah: _tanah,
      cahaya: _cahaya,
      timestamp: timestamp,
    );

    _isConnected = _mqttService.isConnected;
    _lastUpdate = timestamp;
    _historySensor = <SensorData>[..._historySensor, sensorData];
    notifyListeners();

    await _databaseHelper.insertSensorData(sensorData);
    await _checkThreshold();
  }

  Future<void> _checkThreshold() async {
    final DateTime timestamp = _lastUpdate ?? DateTime.now();
    final List<AlertLog> alerts = <AlertLog>[];

    if (_hasSuhu && _suhu > AppConstants.SUHU_MAX) {
      alerts.add(
        AlertLog(
          parameter: AppStrings.alertParameterTemperature,
          pesan:
              'Suhu mencapai ${_suhu.toStringAsFixed(1)}°C - '
              '${AppStrings.actuatorFanLabel} diaktifkan',
          level: 'critical',
          timestamp: timestamp,
        ),
      );
    } else {
      _activeCriticalNotifications.remove(AppStrings.alertParameterTemperature);
    }

    if (_hasTanah && _tanah < AppConstants.TANAH_MIN) {
      alerts.add(
        AlertLog(
          parameter: AppStrings.alertParameterSoil,
          pesan:
              'Kelembaban tanah turun ke ${_tanah.toStringAsFixed(1)}% - '
              '${AppStrings.actuatorPumpLabel} diaktifkan',
          level: 'critical',
          timestamp: timestamp,
        ),
      );
    } else {
      _activeCriticalNotifications.remove(AppStrings.alertParameterSoil);
    }

    if (_hasCahaya && _cahaya < AppConstants.CAHAYA_MIN) {
      alerts.add(
        AlertLog(
          parameter: AppStrings.alertParameterLight,
          pesan: 'Intensitas cahaya turun ke ${_cahaya.toStringAsFixed(1)} lux',
          level: 'warning',
          timestamp: timestamp,
        ),
      );
    }

    for (final AlertLog alert in alerts) {
      await _databaseHelper.insertAlertLog(alert);

      if (alert.level == 'critical' &&
          !_activeCriticalNotifications.contains(alert.parameter)) {
        _activeCriticalNotifications.add(alert.parameter);
        await _notificationService.showCriticalAlert(
          title: AppStrings.criticalNotificationTitle,
          body: alert.pesan,
        );
      }
    }
  }

  Future<void> loadHistory(DateTime from, DateTime to) async {
    _historySensor = await _databaseHelper.getSensorDataByRange(from, to);
    notifyListeners();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }
}
