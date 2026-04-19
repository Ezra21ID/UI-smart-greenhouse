import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_strings.dart';
import '../constants/mqtt_constants.dart';

class MqttConfig {
  const MqttConfig({required this.host, required this.port});

  final String host;
  final int port;
}

enum MqttConnectionEventType {
  connected,
  disconnected,
  reconnecting,
  reconnected,
  failed,
}

class MqttConnectionEvent {
  const MqttConnectionEvent({required this.type, required this.isConnected});

  final MqttConnectionEventType type;
  final bool isConnected;
}

class MqttService {
  static const int _maxRetryAttempts = 3;
  static const Duration _retryDelay = Duration(seconds: 5);

  final StreamController<Map<String, String>> _messageController =
      StreamController<Map<String, String>>.broadcast();
  final StreamController<MqttConnectionEvent> _connectionController =
      StreamController<MqttConnectionEvent>.broadcast();
  final StreamController<String> _noticeController =
      StreamController<String>.broadcast();

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage?>>>?
  _updatesSubscription;

  bool _manualDisconnectInProgress = false;
  bool _wasEverConnected = false;
  MqttConfig? _currentConfig;

  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;
  Stream<Map<String, String>> get messageStream => _messageController.stream;
  Stream<MqttConnectionEvent> get connectionStream =>
      _connectionController.stream;
  Stream<String> get noticeStream => _noticeController.stream;
  MqttConfig get currentConfig =>
      _currentConfig ??
      const MqttConfig(
        host: MqttConstants.BROKER_HOST,
        port: MqttConstants.BROKER_PORT,
      );

  Future<MqttConfig> loadConfig() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String host =
        preferences.getString(MqttConstants.PREF_BROKER_HOST) ??
        MqttConstants.BROKER_HOST;
    final int port =
        preferences.getInt(MqttConstants.PREF_BROKER_PORT) ??
        MqttConstants.BROKER_PORT;

    _currentConfig = MqttConfig(host: host, port: port);
    return _currentConfig!;
  }

  Future<void> saveConfig({required String host, required int port}) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(MqttConstants.PREF_BROKER_HOST, host);
    await preferences.setInt(MqttConstants.PREF_BROKER_PORT, port);
    _currentConfig = MqttConfig(host: host, port: port);
  }

  Future<bool> reconnectWithConfig({
    required String host,
    required int port,
  }) async {
    await saveConfig(host: host, port: port);
    await disconnect();
    return connect(forceReconnect: true);
  }

  Future<bool> connect({bool forceReconnect = false}) async {
    if (isConnected && !forceReconnect) {
      return true;
    }

    _manualDisconnectInProgress = false;
    await _cancelUpdatesSubscription();

    final MqttConfig config = await loadConfig();

    for (int attempt = 1; attempt <= _maxRetryAttempts; attempt++) {
      final MqttServerClient client = _buildClient(config);
      _client = client;

      try {
        await client.connect();

        if (client.connectionStatus?.state == MqttConnectionState.connected) {
          _listenToIncomingMessages(client);
          _subscribeToDefaultTopics();
          return true;
        }
      } catch (error, stackTrace) {
        debugPrint(
          'MqttService.connect attempt $attempt error: '
          '$error\n$stackTrace',
        );
        client.disconnect();
      }

      client.disconnect();

      if (attempt < _maxRetryAttempts) {
        await Future<void>.delayed(_retryDelay);
      }
    }

    _emitConnectionEvent(MqttConnectionEventType.failed);
    return false;
  }

  Future<void> disconnect() async {
    _manualDisconnectInProgress = true;
    await _cancelUpdatesSubscription();
    _client?.disconnect();
    _emitConnectionEvent(MqttConnectionEventType.disconnected);
  }

  void subscribe(String topic) {
    final MqttServerClient? client = _client;

    if (client == null || !isConnected) {
      return;
    }

    client.subscribe(topic, MqttQos.atLeastOnce);
  }

  void publish(String topic, String message) {
    final MqttServerClient? client = _client;

    if (client == null || !isConnected) {
      return;
    }

    final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder()
      ..addString(message);

    client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  Future<void> dispose() async {
    await disconnect();
    await _messageController.close();
    await _connectionController.close();
    await _noticeController.close();
  }

  MqttServerClient _buildClient(MqttConfig config) {
    final MqttServerClient client = MqttServerClient.withPort(
      config.host,
      MqttConstants.CLIENT_ID,
      config.port,
    );

    client.autoReconnect = true;
    client.resubscribeOnAutoReconnect = true;
    client.keepAlivePeriod = 20;
    client.setProtocolV311();
    client.onConnected = _handleConnected;
    client.onDisconnected = _handleDisconnected;
    client.onAutoReconnect = _handleAutoReconnect;
    client.onAutoReconnected = _handleAutoReconnected;
    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(MqttConstants.CLIENT_ID)
        .startClean();

    return client;
  }

  Future<void> _cancelUpdatesSubscription() async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
  }

  void _listenToIncomingMessages(MqttServerClient client) {
    _updatesSubscription = client.updates?.listen((
      List<MqttReceivedMessage<MqttMessage?>> messages,
    ) {
      for (final MqttReceivedMessage<MqttMessage?> receivedMessage
          in messages) {
        final MqttPublishMessage payloadMessage =
            receivedMessage.payload as MqttPublishMessage;
        final String message = MqttPublishPayload.bytesToStringAsString(
          payloadMessage.payload.message,
        );

        _messageController.add(<String, String>{
          MqttConstants.MESSAGE_KEY_TOPIC: receivedMessage.topic,
          MqttConstants.MESSAGE_KEY_PAYLOAD: message,
        });
      }
    });
  }

  void _subscribeToDefaultTopics() {
    for (final String topic in MqttConstants.SUBSCRIBE_TOPICS) {
      subscribe(topic);
    }
  }

  void _handleConnected() {
    _emitConnectionEvent(
      _wasEverConnected
          ? MqttConnectionEventType.reconnected
          : MqttConnectionEventType.connected,
    );
    _wasEverConnected = true;
  }

  void _handleDisconnected() {
    if (_manualDisconnectInProgress) {
      return;
    }

    _emitConnectionEvent(MqttConnectionEventType.disconnected);
  }

  void _handleAutoReconnect() {
    _noticeController.add(AppStrings.snackReconnect);
    _emitConnectionEvent(MqttConnectionEventType.reconnecting);
  }

  void _handleAutoReconnected() {
    _noticeController.add(AppStrings.snackReconnectSuccess);
    _emitConnectionEvent(MqttConnectionEventType.reconnected);
    _subscribeToDefaultTopics();
  }

  void _emitConnectionEvent(MqttConnectionEventType type) {
    if (_connectionController.isClosed) {
      return;
    }

    _connectionController.add(
      MqttConnectionEvent(type: type, isConnected: isConnected),
    );
  }
}
