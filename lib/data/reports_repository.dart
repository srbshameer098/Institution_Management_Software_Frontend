import 'dart:async';

import 'local_db.dart';
import 'fee_payment_repository.dart';

class DailyCollection {
  final DateTime date;
  final double amount;

  DailyCollection(this.date, this.amount);
}

class ReportsRepository {
  final _feePaymentRepo = FeePaymentRepository();
  final _db = LocalDatabase.instance;

  /// Last [days] days including today, oldest first
  Future<List<DailyCollection>> getLastDaysCollection(int days) async {
    final now = DateTime.now();
    final List<DailyCollection> list = [];

    for (int i = days - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(
        Duration(days: i),
      );

      final amount = await _feePaymentRepo.getTotalCollectedOnDate(date);
      list.add(DailyCollection(date, amount));
    }

    return list;
  }
}
