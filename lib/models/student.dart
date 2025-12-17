class Student {
  final int? id; // local DB id
  final String admissionNo;
  final String name;
  final String className;
  final String section;
  final String phone;
  final String parentName;
  final DateTime admissionDate;

  /// PENDING / SYNCED (for future backend sync)
  final String syncStatus;

  /// Optional server id when synced
  final int? serverId;

  Student({
    this.id,
    required this.admissionNo,
    required this.name,
    required this.className,
    required this.section,
    required this.phone,
    required this.parentName,
    required this.admissionDate,
    this.syncStatus = 'PENDING',
    this.serverId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'admission_no': admissionNo,
      'name': name,
      'class_name': className,
      'section': section,
      'phone': phone,
      'parent_name': parentName,
      'admission_date': admissionDate.toIso8601String(),
      'sync_status': syncStatus,
      'server_id': serverId,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      admissionNo: map['admission_no'] as String,
      name: map['name'] as String,
      className: map['class_name'] as String? ?? '',
      section: map['section'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      parentName: map['parent_name'] as String? ?? '',
      admissionDate: DateTime.parse(map['admission_date'] as String),
      syncStatus: map['sync_status'] as String? ?? 'PENDING',
      serverId: map['server_id'] as int?,
    );
  }
  
}
extension StudentCopy on Student {
  Student copyWith({
    int? id,
    String? admissionNo,
    String? name,
    String? className,
    String? section,
    String? phone,
    String? parentName,
    DateTime? admissionDate,
    String? syncStatus,
    int? serverId,
  }) {
    return Student(
      id: id ?? this.id,
      admissionNo: admissionNo ?? this.admissionNo,
      name: name ?? this.name,
      className: className ?? this.className,
      section: section ?? this.section,
      phone: phone ?? this.phone,
      parentName: parentName ?? this.parentName,
      admissionDate: admissionDate ?? this.admissionDate,
      syncStatus: syncStatus ?? this.syncStatus,
      serverId: serverId ?? this.serverId,
    );
  }
}

