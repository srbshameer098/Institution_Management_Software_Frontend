import 'local_db.dart';

import 'fee_payment_repository.dart';

class DashboardRepository {
  final _db = LocalDatabase.instance;
  final _feePaymentRepo = FeePaymentRepository();

  Future<int> getTotalStudents() => _db.getStudentCount();

  Future<Map<String, int>> getAttendanceSummary(DateTime date) =>
      _db.getAttendanceSummaryForDate(date);

  Future<double> getTodayCollection(DateTime date) =>
      _feePaymentRepo.getTotalCollectedOnDate(date);
}

