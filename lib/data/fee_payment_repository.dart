import '../models/fee_payment.dart';
import '../models/fee_payment_item.dart';
import 'local_db.dart';

class FeePaymentRepository {
  final _db = LocalDatabase.instance;

  String _dateKey(DateTime d) {
    // same yyyy-mm-dd pattern we used for attendance
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// Record a payment with its fee head items in a single transaction
  Future<void> recordPayment(
    FeePayment payment,
    List<FeePaymentItem> items,
  ) async {
    final db = await _db.database;

    await db.transaction((txn) async {
      final paymentMap = payment.toMap();
      // override date to store only YYYY-MM-DD
      paymentMap['date'] = _dateKey(payment.date);

      final paymentId = await txn.insert('fee_payments', paymentMap);

      for (final item in items) {
        final map = item.toMap();
        map['payment_id'] = paymentId;
        await txn.insert('fee_payment_items', map);
      }
    });
  }

  /// Get all payments for a given student
  Future<List<FeePayment>> getPaymentsForStudent(int studentId) async {
    final db = await _db.database;
    final res = await db.query(
      'fee_payments',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC, id DESC',
    );
    return res.map((e) => FeePayment.fromMap(e)).toList();
  }

  /// Get payment items for a given payment
  Future<List<FeePaymentItem>> getItemsForPayment(int paymentId) async {
    final db = await _db.database;
    final res = await db.query(
      'fee_payment_items',
      where: 'payment_id = ?',
      whereArgs: [paymentId],
    );
    return res.map((e) => FeePaymentItem.fromMap(e)).toList();
  }

  /// Total amount collected on a specific date (for dashboard)
  Future<double> getTotalCollectedOnDate(DateTime date) async {
    final db = await _db.database;
    final dateStr = _dateKey(date);

    final res = await db.rawQuery(
      '''
      SELECT SUM(total_amount) AS total
      FROM fee_payments
      WHERE date = ?
      ''',
      [dateStr],
    );

    if (res.isEmpty) return 0.0;
    final value = res.first['total'];
    if (value == null) return 0.0;
    return (value as num).toDouble();
  }
}
