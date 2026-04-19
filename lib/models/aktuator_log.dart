// ignore_for_file: non_constant_identifier_names

class AktuatorLog {
  const AktuatorLog({
    this.id,
    required this.nama,
    required this.status,
    required this.trigger_reason,
    required this.timestamp,
  });

  final int? id;
  final String nama;
  final String status;
  final String trigger_reason;
  final DateTime timestamp;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'nama': nama,
      'status': status,
      'trigger_reason': trigger_reason,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory AktuatorLog.fromMap(Map<String, dynamic> map) {
    return AktuatorLog(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      status: map['status'] as String,
      trigger_reason: map['trigger_reason'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }
}
