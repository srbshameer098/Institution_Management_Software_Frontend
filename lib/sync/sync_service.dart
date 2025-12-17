import '../data/local_db.dart';
import '../models/attendence.dart';
import '../models/student.dart';
import '../models/staff.dart';
import '../network/api_client.dart';
import 'sync_status.dart';

class SyncService {
  final LocalDatabase _db = LocalDatabase.instance;
  final ApiClient _apiClient = ApiClient();

  /// Call this from UI: tries to sync everything
  Future<void> syncAll() async {
    // In real app you might check connectivity first
    await syncStudents();
    await syncStaff();
    await syncAttendance();
    // Later: syncFees();
  }

  // ------------ STUDENTS ---------------

  Future<void> syncStudents() async {
    final pending = await _db.getPendingStudents();
    for (final s in pending) {
      try {
        final body = _studentToApiJson(s);

        // If serverId is null → create, else update
        Map<String, dynamic> res;
        if (s.serverId == null) {
          res = await _apiClient.postJson('/students', body);
        } else {
          res = await _apiClient.putJson('/students/${s.serverId}', body);
        }

        final serverId = res['id'] as int; // backend should return new ID
        await _db.markStudentSynced(s.id!, serverId);
      } catch (e) {
        // If any student fails, keep it PENDING and continue with next
        print('Failed to sync student ${s.id}: $e');
      }
    }
  }

  Map<String, dynamic> _studentToApiJson(Student s) {
    return {
      'local_id': s.id,
      'server_id': s.serverId,
      'admission_no': s.admissionNo,
      'name': s.name,
      'class_name': s.className,
      'section': s.section,
      'phone_no': s.phone,
      'parent_name': s.parentName,
      'address': '',
      'admission_date': s.admissionDate.toIso8601String(),
      'status': 'ACTIVE', // you can add status later if needed
    };
  }

  // ------------ STAFF ---------------

  Future<void> syncStaff() async {
    final pending = await _db.getPendingStaff();
    for (final st in pending) {
      try {
        final body = _staffToApiJson(st);

        Map<String, dynamic> res;
        if (st.serverId == null) {
          res = await _apiClient.postJson('/staff', body);
        } else {
          res = await _apiClient.putJson('/staff/${st.serverId}', body);
        }

        final serverId = res['id'] as int;
        await _db.markStaffSynced(st.id!, serverId);
      } catch (e) {
        print('Failed to sync staff ${st.id}: $e');
      }
    }
  }

  Map<String, dynamic> _staffToApiJson(Staff s) {
    return {
      'local_id': s.id,
      'server_id': s.serverId,
      'name': s.name,
      'role': s.role,
      'phone': s.phone,
      'email': s.email,
      'address': s.address,
      'salary': s.salary,
      'join_date': s.joinDate?.toIso8601String(),
      'status': s.status,
    };
  }

  // ------------ ATTENDANCE ---------------

  Future<void> syncAttendance() async {
    final pending = await _db.getPendingAttendance();
    for (final a in pending) {
      try {
        final body = _attendanceToApiJson(a);

        // For simplicity assume only POST; backend can detect duplicates
        await _apiClient.postJson('/attendance', body);

        await _db.markAttendanceSynced(a.id!);
      } catch (e) {
        print('Failed to sync attendance ${a.id}: $e');
      }
    }
  }

// ------------ FEE PAYMENTS  ------------------

  Map<String, dynamic> _attendanceToApiJson(Attendance a) {
    return {
      'local_id': a.id,
      'student_id': a.studentId,
      'date': a.date.toIso8601String(),
      'status': a.status,
      'remarks': a.remarks,
    };
  }

   Future<void> syncFeePayments() async {
    final pending = await _db.getPendingFeePayments();

    for (final pay in pending) {
      try {
        final items = await _db.getFeePaymentItems(pay.id!);

        final body = {
          'local_id': pay.id,
          'student_id': pay.studentId,
          'date': pay.date.toIso8601String(),
          'method': pay.method,
          'notes': pay.notes,
          'items': items
              .map((it) => {
                    'fee_head_id': it.feeHeadId,
                    'amount': it.amount,
                  })
              .toList(),
        };

        final res = await _apiClient.postJson('/fee-payments', body);

        final serverId = (res['id'] as num).toInt();
        await _db.markFeePaymentSynced(pay.id!, serverId);
      } catch (e) {
        print('Failed to sync fee payment ${pay.id}: $e');
      }
    }
  }


  // ------------ FEES (later) ---------------
  // You can add:
  // - getPendingFeePayments()
  // - markFeePaymentSynced()
  // - syncFeePayments()
  // using a similar pattern.
}
