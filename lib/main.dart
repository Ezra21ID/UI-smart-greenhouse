import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/database/database_helper.dart';
import 'core/services/mqtt_service.dart';
import 'core/services/notification_service.dart';
import 'providers/aktuator_provider.dart';
import 'providers/sensor_provider.dart';
import 'screens/control/control_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/notification/notification_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize();

  final MqttService mqttService = MqttService();
  final DatabaseHelper databaseHelper = DatabaseHelper.instance;

  runApp(
    SmartGreenhouseApp(
      mqttService: mqttService,
      databaseHelper: databaseHelper,
    ),
  );
}

class SmartGreenhouseApp extends StatefulWidget {
  const SmartGreenhouseApp({
    super.key,
    required this.mqttService,
    required this.databaseHelper,
  });

  final MqttService mqttService;
  final DatabaseHelper databaseHelper;

  @override
  State<SmartGreenhouseApp> createState() => _SmartGreenhouseAppState();
}

class _SmartGreenhouseAppState extends State<SmartGreenhouseApp> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<String>? _noticeSubscription;

  @override
  void initState() {
    super.initState();
    _noticeSubscription = widget.mqttService.noticeStream.listen((
      String message,
    ) {
      _scaffoldMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }

  @override
  void dispose() {
    _noticeSubscription?.cancel();
    unawaited(widget.mqttService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SensorProvider>(
          create: (_) => SensorProvider(
            mqttService: widget.mqttService,
            databaseHelper: widget.databaseHelper,
            notificationService: NotificationService.instance,
          ),
        ),
        ChangeNotifierProvider<AktuatorProvider>(
          create: (_) => AktuatorProvider(
            mqttService: widget.mqttService,
            databaseHelper: widget.databaseHelper,
          )..loadAktuatorLogs(),
        ),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: _scaffoldMessengerKey,
        debugShowCheckedModeBanner: false,
        title: AppStrings.appName,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        ),
        initialRoute: SplashScreen.routeName,
        routes: <String, WidgetBuilder>{
          SplashScreen.routeName: (_) => const SplashScreen(),
          HomeScreen.routeName: (_) => const HomeScreen(),
          ControlScreen.routeName: (_) => const ControlScreen(),
          HistoryScreen.routeName: (_) => const HistoryScreen(),
          NotificationScreen.routeName: (_) => const NotificationScreen(),
        },
      ),
    );
  }
}
