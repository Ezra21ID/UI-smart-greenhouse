import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/aktuator_log.dart';
import '../../models/alert_log.dart';
import '../../models/sensor_data.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _databaseName = 'greenhouse.db';
  static const int _databaseVersion = 1;

  static const String _sensorDataTable = 'sensor_data';
  static const String _aktuatorLogTable = 'aktuator_log';
  static const String _alertLogTable = 'alert_log';

  Database? _database;
  final StreamController<int> _alertCountController =
      StreamController<int>.broadcast();

  Stream<int> get alertCountStream => _alertCountController.stream;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String databasesPath = await getDatabasesPath();
    final String path = join(databasesPath, _databaseName);

    return openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_sensorDataTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        suhu REAL NOT NULL,
        kelembaban_udara REAL NOT NULL,
        kelembaban_tanah REAL NOT NULL,
        cahaya REAL NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_aktuatorLogTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        status TEXT NOT NULL,
        trigger_reason TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_alertLogTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parameter TEXT NOT NULL,
        pesan TEXT NOT NULL,
        level TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insertSensorData(SensorData data) async {
    try {
      final Database db = await database;
      return db.insert(_sensorDataTable, data.toMap());
    } catch (error, stackTrace) {
      debugPrint('Database insertSensorData error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<List<SensorData>> getSensorDataByRange(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _sensorDataTable,
        where: 'timestamp BETWEEN ? AND ?',
        whereArgs: <Object>[
          from.millisecondsSinceEpoch,
          to.millisecondsSinceEpoch,
        ],
        orderBy: 'timestamp ASC',
      );

      return maps.map(SensorData.fromMap).toList();
    } catch (error, stackTrace) {
      debugPrint('Database getSensorDataByRange error: $error\n$stackTrace');
      return <SensorData>[];
    }
  }

  Future<int> insertAktuatorLog(AktuatorLog log) async {
    try {
      final Database db = await database;
      return db.insert(_aktuatorLogTable, log.toMap());
    } catch (error, stackTrace) {
      debugPrint('Database insertAktuatorLog error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<List<AktuatorLog>> getAktuatorLogs() async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _aktuatorLogTable,
        orderBy: 'timestamp DESC',
      );

      return maps.map(AktuatorLog.fromMap).toList();
    } catch (error, stackTrace) {
      debugPrint('Database getAktuatorLogs error: $error\n$stackTrace');
      return <AktuatorLog>[];
    }
  }

  Future<int> insertAlertLog(AlertLog alert) async {
    try {
      final Database db = await database;
      final Map<String, dynamic> data = alert.toMap()
        ..putIfAbsent('is_read', () => 0);

      final int id = await db.insert(_alertLogTable, data);
      await _emitAlertCount();
      return id;
    } catch (error, stackTrace) {
      debugPrint('Database insertAlertLog error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<List<AlertLog>> getAlertLogs() async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _alertLogTable,
        orderBy: 'timestamp DESC',
      );

      return maps.map(AlertLog.fromMap).toList();
    } catch (error, stackTrace) {
      debugPrint('Database getAlertLogs error: $error\n$stackTrace');
      return <AlertLog>[];
    }
  }

  Future<List<AlertLog>> getUnreadAlerts() async {
    try {
      final Database db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _alertLogTable,
        where: 'is_read = ?',
        whereArgs: <Object>[0],
        orderBy: 'timestamp DESC',
      );

      return maps.map(AlertLog.fromMap).toList();
    } catch (error, stackTrace) {
      debugPrint('Database getUnreadAlerts error: $error\n$stackTrace');
      return <AlertLog>[];
    }
  }

  Future<int> getUnreadAlertCount() async {
    try {
      final Database db = await database;
      final List<Map<String, Object?>> result = await db.rawQuery(
        'SELECT COUNT(*) AS count FROM $_alertLogTable WHERE is_read = 0',
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (error, stackTrace) {
      debugPrint('Database getUnreadAlertCount error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<int> deleteAlert(int id) async {
    try {
      final Database db = await database;
      final int deletedCount = await db.delete(
        _alertLogTable,
        where: 'id = ?',
        whereArgs: <Object>[id],
      );

      await _emitAlertCount();
      return deletedCount;
    } catch (error, stackTrace) {
      debugPrint('Database deleteAlert error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<int> deleteAllAlerts() async {
    try {
      final Database db = await database;
      final int deletedCount = await db.delete(_alertLogTable);

      await _emitAlertCount();
      return deletedCount;
    } catch (error, stackTrace) {
      debugPrint('Database deleteAllAlerts error: $error\n$stackTrace');
      return 0;
    }
  }

  Future<void> _emitAlertCount() async {
    if (_alertCountController.isClosed) {
      return;
    }

    final int unreadCount = await getUnreadAlertCount();
    _alertCountController.add(unreadCount);
  }
}
