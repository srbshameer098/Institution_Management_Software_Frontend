class Attendance {
  final int? id;
  final int studentId;
  final DateTime date;
  final String status;     // 'P' / 'A'
  final String? remarks;
  final String syncStatus; // 'PENDING' / 'SYNCED'
  final int? serverId;

  Attendance({
    this.id,
    required this.studentId,
    required this.date,
    required this.status,
    this.remarks,
    this.syncStatus = 'PENDING',
    this.serverId,
  });

  Attendance copyWith({
    int? id,
    int? studentId,
    DateTime? date,
    String? status,
    String? remarks,
    String? syncStatus,
    int? serverId,
  }) {
    return Attendance(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      syncStatus: syncStatus ?? this.syncStatus,
      serverId: serverId ?? this.serverId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'date': date.toIso8601String(),
      'status': status,
      'remarks': remarks,
      'sync_status': syncStatus,
      'server_id': serverId,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      date: DateTime.parse(map['date'] as String),
      status: map['status'] as String,
      remarks: map['remarks'] as String?,
      syncStatus: map['sync_status'] as String? ?? 'PENDING',
      serverId: map['server_id'] as int?,
    );
  }
}
