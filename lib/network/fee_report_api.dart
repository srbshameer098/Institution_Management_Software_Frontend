import 'package:intl/intl.dart';

import '../models/fee_report.dart';
import 'api_client.dart';

class FeeReportApi {
  final ApiClient _client = ApiClient();
  final _df = DateFormat('yyyy-MM-dd');

  Future<FeeReport> fetchFeeReport({
    required DateTime from,
    required DateTime to,
  }) async {
    final fromStr = _df.format(from);
    final toStr = _df.format(to);

    final path = '/reports/fees?from=$fromStr&to=$toStr';

    final json = await _client.getJson(path);
    return FeeReport.fromJson(json);
  }
}
