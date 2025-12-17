import '../models/staff.dart';
import '../network/staff_api.dart';
import 'local_db.dart';

class StaffRepository {
  final _db = LocalDatabase.instance;
    final StaffApi _api = StaffApi();


 Future<List<Staff>> getStaff() => _db.getStaff(); // implement in LocalDatabase

  Future<void> insertOrUpdate(Staff s) async {
    if (s.id == null) {
      // insert new
      await _db.insertStaff(s);
    } else {
      await _db.updateStaff(s);
    }
  }

  Future<void> deleteStaff(int id) async {
    await _db.deleteStaff(id);
  }

  // Optional: full online-first save like we did for Student
  Future<Staff> saveWithBackend(Staff s) async {
    try {
      final res = await _api.createStaff(s);
      final serverId = res['id'] as int;

      final synced = s.copyWith(
        serverId: serverId,
        syncStatus: 'SYNCED',
      );

      final newId = await _db.insertStaff(synced);
      return synced.copyWith(id: newId);
    } catch (e) {
      // offline / error → store as PENDING
      final pending = s.copyWith(
        syncStatus: 'PENDING',
      );
      final newId = await _db.insertStaff(pending);
      return pending.copyWith(id: newId);
    }
  }
}