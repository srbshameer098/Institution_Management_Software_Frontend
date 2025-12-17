import '../network/api_client.dart';
import '../models/student.dart';

class StudentApi {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> createStudent(Student s) async {
    final body = {
      'admission_no': s.admissionNo,
      'name': s.name,
      'class_name': s.className,
      'section': s.section,
      'phone_no': s.phone,
      'parent_name': s.parentName,
      // 'address': s.address,
    };

    // POST /students (Go backend)
    final json = await _client.postJson('/students', body);
    return json; // contains "id", etc.
  }

  Future<Map<String, dynamic>> updateStudent(Student s, int serverId) async {
    final body = {
      'admission_no': s.admissionNo,
      'name': s.name,
      'class_name': s.className,
      'section': s.section,
      'phone_no': s.phone,
      'parent_name': s.parentName,
      // 'address': s.address,
    };

    // PUT /students/{id}
    final json = await _client.putJson('/students/$serverId', body);
    return json;
  }
}
