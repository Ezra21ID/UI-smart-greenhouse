// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

class AppConstants {
  const AppConstants._();

  static const double SUHU_MAX = 35.0;
  static const double TANAH_MIN = 40.0;
  static const double CAHAYA_MIN = 300.0;

  static const Color HIJAU = Color(0xFF4CAF50);
  static const Color MERAH = Color(0xFFF44336);
  static const Color KUNING = Color(0xFFFF9800);
  static const Color BIRU = Color(0xFF2196F3);

  static const String AKTUATOR_KIPAS = 'kipas';
  static const String AKTUATOR_POMPA = 'pompa';
  static const String AKTUATOR_LAMPU = 'lampu';
}
