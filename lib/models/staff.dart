class Staff {
  final int? id;
  final String name;
  final String? role;
  final String? phone;
  final String? email;
  final String? address;
  final double? salary;
  final DateTime? joinDate;
  final String status;      // ACTIVE / INACTIVE
  final String syncStatus;  // PENDING / SYNCED
  final int? serverId;

  Staff({
    this.id,
    required this.name,
    this.role,
    this.phone,
    this.email,
    this.address,
    this.salary,
    this.joinDate,
    this.status = 'ACTIVE',
    this.syncStatus = 'PENDING',
    this.serverId,
  });
  Staff copyWith({
    int? id,
    String? name,
    String? role,
    String? phone,
    String? email,
    String? address,
    double? salary,
    DateTime? joinDate,
    String? status,
    String? syncStatus,
    int? serverId,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      salary: salary ?? this.salary,
      joinDate: joinDate ?? this.joinDate,
      status: status ?? this.status,
      syncStatus: syncStatus ?? this.syncStatus,
      serverId: serverId ?? this.serverId,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'email': email,
      'address': address,
      'salary': salary,
      'join_date': joinDate?.toIso8601String(),
      'status': status,
      'sync_status': syncStatus,
      'server_id': serverId,
    };
  }

  factory Staff.fromMap(Map<String, dynamic> map) {
    return Staff(
      id: map['id'] as int?,
      name: map['name'] as String,
      role: map['role'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      salary: map['salary'] != null ? (map['salary'] as num).toDouble() : null,
      joinDate: map['join_date'] != null
          ? DateTime.parse(map['join_date'] as String)
          : null,
      status: map['status'] as String? ?? 'ACTIVE',
      syncStatus: map['sync_status'] as String? ?? 'PENDING',
      serverId: map['server_id'] as int?,
    );
  }
}
