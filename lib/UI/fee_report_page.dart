import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/fee_report.dart';
import '../network/fee_report_api.dart';
import '../network/receipt_pdf_service.dart';

class FeeReportPage extends StatefulWidget {
  const FeeReportPage({super.key});

  @override
  State<FeeReportPage> createState() => _FeeReportPageState();
}

class _FeeReportPageState extends State<FeeReportPage> {
  final FeeReportApi _api = FeeReportApi();
  final DateFormat _df = DateFormat('yyyy-MM-dd');

  late DateTime _from;
  late DateTime _to;

  bool _loading = false;
  String? _error;
  FeeReport? _report;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _to = DateTime(now.year, now.month, now.day);
    _from = DateTime(now.year, now.month, 1); // first day of month

    _loadReport();
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _from,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _from = picked);
      _loadReport();
    }
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _to = picked);
      _loadReport();
    }
  }

  Future<void> _loadReport() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final r = await _api.fetchFeeReport(from: _from, to: _to);
      setState(() {
        _report = r;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fee Payments Report'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date range filter
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickFrom,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'From',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(_df.format(_from)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: _pickTo,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'To',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(_df.format(_to)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Reload',
                  onPressed: _loading ? null : _loadReport,
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Expanded(
                child: Center(
                  child: Text(
                    'Error: $_error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else if (_report == null || _report!.payments.isEmpty)
              const Expanded(
                child: Center(child: Text('No payments in this period')),
              )
            else ...[
              _buildSummaryCard(theme, _report!),
              const SizedBox(height: 12),
              Expanded(child: _buildPaymentsList(_report!)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeData theme, FeeReport report) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Payments: ${report.count}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Amount: ₹${report.totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'From ${report.from}  to  ${report.to}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentsList(FeeReport report) {
    final payments = report.payments;

    return ListView.separated(
      itemCount: payments.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final p = payments[index];

        final displayName =
            p.studentName.isNotEmpty ? p.studentName : 'Student #${p.studentId}';

        return ListTile(
          leading: CircleAvatar(
            child: Text(p.id.toString()),
          ),
          title: Text('$displayName'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Date: ${p.date}'),
              if (p.method.isNotEmpty) Text('Method: ${p.method}'),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹${p.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                tooltip: 'Open Receipt PDF',
                icon: const Icon(Icons.picture_as_pdf),
                onPressed: () => ReceiptPdfService.openReceiptPdf(p.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
