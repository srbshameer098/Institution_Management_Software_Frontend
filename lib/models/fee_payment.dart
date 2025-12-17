import 'fee_payment_item.dart';

class FeePayment {
  final int? id;
  final int studentId;
  final double totalAmount;
  final DateTime date;
  final String? method;
  final String? notes;

  /// SYNC FIELDS
  final String syncStatus; // 'PENDING' / 'SYNCED'
  final int? serverId;

  /// Optional – attached when loading with items
  final List<FeePaymentItem>? items;

  FeePayment({
    this.id,
    required this.studentId,
    required this.totalAmount,
    required this.date,
    this.method,
    this.notes,
    this.syncStatus = 'PENDING',
    this.serverId,
    this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'total_amount': totalAmount,
      'date': date.toIso8601String(),
      'method': method,
      'notes': notes,
      'sync_status': syncStatus,
      'server_id': serverId,
    };
  }

  factory FeePayment.fromMap(Map<String, dynamic> map) {
    return FeePayment(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      totalAmount: (map['total_amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      method: map['method'] as String?,
      notes: map['notes'] as String?,
      syncStatus: map['sync_status'] as String? ?? 'PENDING',
      serverId: map['server_id'] as int?,
    );
  }

  FeePayment copyWith({
    int? id,
    int? studentId,
    double? totalAmount,
    DateTime? date,
    String? method,
    String? notes,
    String? syncStatus,
    int? serverId,
    List<FeePaymentItem>? items,
  }) {
    return FeePayment(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      totalAmount: totalAmount ?? this.totalAmount,
      date: date ?? this.date,
      method: method ?? this.method,
      notes: notes ?? this.notes,
      syncStatus: syncStatus ?? this.syncStatus,
      serverId: serverId ?? this.serverId,
      items: items ?? this.items,
    );
  }
}
