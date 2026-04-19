class AlertLog {
  const AlertLog({
    this.id,
    required this.parameter,
    required this.pesan,
    required this.level,
    required this.timestamp,
  });

  final int? id;
  final String parameter;
  final String pesan;
  final String level;
  final DateTime timestamp;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'parameter': parameter,
      'pesan': pesan,
      'level': level,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory AlertLog.fromMap(Map<String, dynamic> map) {
    return AlertLog(
      id: map['id'] as int?,
      parameter: map['parameter'] as String,
      pesan: map['pesan'] as String,
      level: map['level'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }
}
