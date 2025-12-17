import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/attendence.dart'; // your Attendance model (note your spelling)
import 'api_client.dart';

class AttendanceApi {
  final ApiClient _client = ApiClient();

  /// Send one attendance record to backend: POST /attendance
  Future<void> postAttendance(Attendance a) async {
    final body = {
      'local_id': a.id ?? 0,
      'student_id': a.studentId,
      'date': a.date.toIso8601String(),
      'status': a.status,
      'remarks': a.remarks,
    };

    await _client.postJson('/attendance', body);
  }
}
