import '../network/api_client.dart';
import '../models/staff.dart';

class StaffApi {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> createStaff(Staff s) async {
    final body = {
      'local_id': s.id ?? 0,
      'server_id': s.serverId ?? 0,
      'name': s.name,
      'role': s.role,
      'phone': s.phone,
      'email': s.email,
      'address': s.address,
      'salary': s.salary ?? 0.0,
      'join_date': s.joinDate?.toIso8601String(),
      'status': s.status ?? 'ACTIVE',
    };

    // Go backend: POST /staff
    final json = await _client.postJson('/staff', body);
    return json; // will contain "id"
  }

  Future<Map<String, dynamic>> updateStaff(Staff s, int serverId) async {
    final body = {
      'local_id': s.id ?? 0,
      'server_id': serverId,
      'name': s.name,
      'role': s.role,
      'phone': s.phone,
      'email': s.email,
      'address': s.address,
      'salary': s.salary ?? 0.0,
      'join_date': s.joinDate?.toIso8601String(),
      'status': s.status ?? 'ACTIVE',
    };

    // If later you add PUT /staff/{id} in Go, this will be used.
    final json = await _client.putJson('/staff/$serverId', body);
    return json;
  }
}
