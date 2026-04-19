import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/mqtt_constants.dart';
import '../core/database/database_helper.dart';
import '../core/services/mqtt_service.dart';
import '../models/aktuator_log.dart';

class AktuatorState {
  const AktuatorState({
    this.isActive = false,
    this.mode = 'AUTO',
    this.triggerReason,
  });

  final bool isActive;
  final String mode;
  final String? triggerReason;

  AktuatorState copyWith({
    bool? isActive,
    String? mode,
    String? triggerReason,
  }) {
    return AktuatorState(
      isActive: isActive ?? this.isActive,
      mode: mode ?? this.mode,
      triggerReason: triggerReason ?? this.triggerReason,
    );
  }
}

class AktuatorProvider extends ChangeNotifier {
  AktuatorProvider({MqttService? mqttService, DatabaseHelper? databaseHelper})
    : _mqttService = mqttService ?? MqttService(),
      _databaseHelper = databaseHelper ?? DatabaseHelper.instance {
    _messageSubscription = _mqttService.messageStream.listen((
      Map<String, String> payload,
    ) async {
      final String? topic = payload[MqttConstants.MESSAGE_KEY_TOPIC];
      final String? message = payload[MqttConstants.MESSAGE_KEY_PAYLOAD];

      if (topic == null || message == null) {
        return;
      }

      final String? nama = _statusTopicToNama(topic);

      if (nama == null) {
        return;
      }

      await updateStatus(nama, message);
    });
  }

  final MqttService _mqttService;
  final DatabaseHelper _databaseHelper;

  StreamSubscription<Map<String, String>>? _messageSubscription;

  final Map<String, AktuatorState> _aktuatorStates = <String, AktuatorState>{
    AppConstants.AKTUATOR_KIPAS: const AktuatorState(),
    AppConstants.AKTUATOR_POMPA: const AktuatorState(),
    AppConstants.AKTUATOR_LAMPU: const AktuatorState(),
  };

  List<AktuatorLog> _aktuatorLogs = <AktuatorLog>[];

  Map<String, AktuatorState> get aktuatorStates =>
      Map<String, AktuatorState>.unmodifiable(_aktuatorStates);
  List<AktuatorLog> get aktuatorLogs =>
      List<AktuatorLog>.unmodifiable(_aktuatorLogs);
  AktuatorState get kipasState => _aktuatorStates[AppConstants.AKTUATOR_KIPAS]!;
  AktuatorState get pompaState => _aktuatorStates[AppConstants.AKTUATOR_POMPA]!;
  AktuatorState get lampuState => _aktuatorStates[AppConstants.AKTUATOR_LAMPU]!;

  Future<void> updateStatus(String nama, String status) async {
    final String? normalizedNama = _normalizeNama(nama);

    if (normalizedNama == null) {
      return;
    }

    final bool isActive = _statusToBool(status);
    final String normalizedStatus = isActive ? 'ON' : 'OFF';
    final String reason = AppStrings.actuatorReasonMqtt;

    _aktuatorStates[normalizedNama] = _aktuatorStates[normalizedNama]!.copyWith(
      isActive: isActive,
      triggerReason: reason,
    );

    final AktuatorLog log = AktuatorLog(
      nama: normalizedNama,
      status: normalizedStatus,
      trigger_reason: reason,
      timestamp: DateTime.now(),
    );

    _aktuatorLogs = <AktuatorLog>[log, ..._aktuatorLogs];
    notifyListeners();

    await _databaseHelper.insertAktuatorLog(log);
  }

  Future<void> setMode(String nama, String mode) async {
    final String? normalizedNama = _normalizeNama(nama);
    final String normalizedMode = mode.toUpperCase();

    if (normalizedNama == null ||
        (normalizedMode != 'AUTO' && normalizedMode != 'MANUAL')) {
      return;
    }

    final String? topic = _modeTopicFor(normalizedNama);

    if (topic == null) {
      return;
    }

    _mqttService.publish(topic, normalizedMode);

    final String reason =
        '${AppStrings.actuatorModeChangedPrefix}$normalizedMode';

    _aktuatorStates[normalizedNama] = _aktuatorStates[normalizedNama]!.copyWith(
      mode: normalizedMode,
      triggerReason: reason,
    );

    final AktuatorLog log = AktuatorLog(
      nama: normalizedNama,
      status: normalizedMode,
      trigger_reason: reason,
      timestamp: DateTime.now(),
    );

    _aktuatorLogs = <AktuatorLog>[log, ..._aktuatorLogs];
    notifyListeners();

    await _databaseHelper.insertAktuatorLog(log);
  }

  Future<void> toggleManual(String nama) async {
    final String? normalizedNama = _normalizeNama(nama);

    if (normalizedNama == null) {
      return;
    }

    final AktuatorState currentState = _aktuatorStates[normalizedNama]!;
    final bool nextState = !currentState.isActive;
    final String command = nextState ? 'ON' : 'OFF';
    final String? topic = _commandTopicFor(normalizedNama);

    if (topic == null) {
      return;
    }

    _mqttService.publish(topic, command);

    const String reason = AppStrings.actuatorReasonManual;

    _aktuatorStates[normalizedNama] = currentState.copyWith(
      isActive: nextState,
      triggerReason: reason,
    );

    final AktuatorLog log = AktuatorLog(
      nama: normalizedNama,
      status: command,
      trigger_reason: reason,
      timestamp: DateTime.now(),
    );

    _aktuatorLogs = <AktuatorLog>[log, ..._aktuatorLogs];
    notifyListeners();

    await _databaseHelper.insertAktuatorLog(log);
  }

  Future<void> loadAktuatorLogs() async {
    _aktuatorLogs = await _databaseHelper.getAktuatorLogs();
    notifyListeners();
  }

  String? _normalizeNama(String nama) {
    switch (nama.toLowerCase()) {
      case AppConstants.AKTUATOR_KIPAS:
        return AppConstants.AKTUATOR_KIPAS;
      case AppConstants.AKTUATOR_POMPA:
        return AppConstants.AKTUATOR_POMPA;
      case AppConstants.AKTUATOR_LAMPU:
        return AppConstants.AKTUATOR_LAMPU;
      default:
        return null;
    }
  }

  String? _statusTopicToNama(String topic) {
    switch (topic) {
      case MqttConstants.TOPIC_STATUS_KIPAS:
        return AppConstants.AKTUATOR_KIPAS;
      case MqttConstants.TOPIC_STATUS_POMPA:
        return AppConstants.AKTUATOR_POMPA;
      case MqttConstants.TOPIC_STATUS_LAMPU:
        return AppConstants.AKTUATOR_LAMPU;
      default:
        return null;
    }
  }

  String? _commandTopicFor(String nama) {
    switch (nama) {
      case AppConstants.AKTUATOR_KIPAS:
        return MqttConstants.TOPIC_CMD_KIPAS;
      case AppConstants.AKTUATOR_POMPA:
        return MqttConstants.TOPIC_CMD_POMPA;
      case AppConstants.AKTUATOR_LAMPU:
        return MqttConstants.TOPIC_CMD_LAMPU;
      default:
        return null;
    }
  }

  String? _modeTopicFor(String nama) {
    switch (nama) {
      case AppConstants.AKTUATOR_KIPAS:
        return MqttConstants.TOPIC_MODE_KIPAS;
      case AppConstants.AKTUATOR_POMPA:
        return MqttConstants.TOPIC_MODE_POMPA;
      case AppConstants.AKTUATOR_LAMPU:
        return MqttConstants.TOPIC_MODE_LAMPU;
      default:
        return null;
    }
  }

  bool _statusToBool(String status) {
    final String normalizedStatus = status.trim().toUpperCase();
    return normalizedStatus == 'ON' ||
        normalizedStatus == '1' ||
        normalizedStatus == 'TRUE' ||
        normalizedStatus == 'ACTIVE';
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    super.dispose();
  }
}
