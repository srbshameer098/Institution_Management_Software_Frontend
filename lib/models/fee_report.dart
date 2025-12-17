class FeePaymentReportRow {
  final int id;
  final int studentId;
  final String studentName;
  final String date; // ISO string from backend
  final String method;
  final double totalAmount;

  FeePaymentReportRow({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.method,
    required this.totalAmount,
  });

  factory FeePaymentReportRow.fromJson(Map<String, dynamic> json) {
    return FeePaymentReportRow(
      id: json['id'] as int,
      studentId: json['student_id'] as int,
      studentName: (json['student_name'] ?? '') as String,
      date: (json['date'] ?? '') as String,
      method: (json['method'] ?? '') as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
    );
  }
}

class FeeReport {
  final String from;
  final String to;
  final double totalAmount;
  final int count;
  final List<FeePaymentReportRow> payments;

  FeeReport({
    required this.from,
    required this.to,
    required this.totalAmount,
    required this.count,
    required this.payments,
  });

  factory FeeReport.fromJson(Map<String, dynamic> json) {
    final list = (json['payments'] as List<dynamic>? ?? [])
        .map((e) => FeePaymentReportRow.fromJson(e as Map<String, dynamic>))
        .toList();

    return FeeReport(
      from: (json['from'] ?? '') as String,
      to: (json['to'] ?? '') as String,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as int?) ?? list.length,
      payments: list,
    );
  }
}
