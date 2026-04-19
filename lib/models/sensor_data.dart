// ignore_for_file: non_constant_identifier_names

class SensorData {
  const SensorData({
    this.id,
    required this.suhu,
    required this.kelembaban_udara,
    required this.kelembaban_tanah,
    required this.cahaya,
    required this.timestamp,
  });

  final int? id;
  final double suhu;
  final double kelembaban_udara;
  final double kelembaban_tanah;
  final double cahaya;
  final DateTime timestamp;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'suhu': suhu,
      'kelembaban_udara': kelembaban_udara,
      'kelembaban_tanah': kelembaban_tanah,
      'cahaya': cahaya,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      id: map['id'] as int?,
      suhu: (map['suhu'] as num).toDouble(),
      kelembaban_udara: (map['kelembaban_udara'] as num).toDouble(),
      kelembaban_tanah: (map['kelembaban_tanah'] as num).toDouble(),
      cahaya: (map['cahaya'] as num).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }

  SensorData copyWith({
    int? id,
    double? suhu,
    double? kelembaban_udara,
    double? kelembaban_tanah,
    double? cahaya,
    DateTime? timestamp,
  }) {
    return SensorData(
      id: id ?? this.id,
      suhu: suhu ?? this.suhu,
      kelembaban_udara: kelembaban_udara ?? this.kelembaban_udara,
      kelembaban_tanah: kelembaban_tanah ?? this.kelembaban_tanah,
      cahaya: cahaya ?? this.cahaya,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
