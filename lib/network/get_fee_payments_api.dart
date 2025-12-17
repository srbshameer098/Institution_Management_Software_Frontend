import '../network/api_client.dart';
import '../models/fee_payment.dart';
import '../models/fee_payment_item.dart';

class GetFeePaymentsApi {
  final ApiClient _client = ApiClient();

  /// Get all payments for a student from backend
  Future<List<FeePayment>> getPaymentsForStudent(int studentId) async {
    final json = await _client.getJson('/fee-payments?student_id=$studentId');
    // json is a List<dynamic>
    final list = (json as List)
        .map((e) => FeePayment.fromMap(e as Map<String, dynamic>))
        .toList();
    return list;
  }
}
