import 'package:intl/intl.dart';
import 'api_client.dart';

class FeeItemInput {
  final int feeHeadId;
  final double amount;

  FeeItemInput({required this.feeHeadId, required this.amount});
}

class FeePaymentsApi {
  final ApiClient _client = ApiClient();
  final _df = DateFormat(
    'yyyy-MM-ddTHH:mm:ss',
  ); // or just use date.toIso8601String()

  Future<Map<String, dynamic>> createFeePayment({
    required int studentId,
    required DateTime date,
    required String method,
    required String notes,
    required List<FeeItemInput> items,
  }) async {
    final body = {
      'local_id': 0, // not used by backend currently
      'student_id': studentId,
      'date': date.toIso8601String(), // matches Go's string field
      'method': method,
      'notes': notes,
      'items': items
          .map((e) => {'fee_head_id': e.feeHeadId, 'amount': e.amount})
          .toList(),
    };

    return _client.postJson('/fee-payments', body);
  }
}
