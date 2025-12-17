import '../models/attendence.dart';
import 'local_db.dart';

class AttendanceRepository {
  final _db = LocalDatabase.instance;

  /// Save list for a given day:
  /// 1) delete old attendance for that date
  /// 2) insert new rows
  Future<void> replaceAttendanceForDate(
      DateTime date, List<Attendance> list) async {
    // delete existing for that day
    await _db.deleteAttendanceForDate(date);

    // insert new
    for (var att in list) {
      await _db.insertAttendance(att);
    }
  }

  Future<List<Attendance>> getByDate(DateTime date) {
    return _db.getAttendanceForDate(date);
  }

  Future<void> deleteByDate(DateTime date) {
    return _db.deleteAttendanceForDate(date);
  }
}
