import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/student_repository.dart';
import '../models/student.dart';
import '../models/fee_payment.dart';
import '../network/fee_payments_api.dart';
import '../network/get_fee_payments_api.dart';

class FeePaymentsListPage extends StatefulWidget {
  const FeePaymentsListPage({super.key});

  @override
  State<FeePaymentsListPage> createState() => _FeePaymentsListPageState();
}

class _FeePaymentsListPageState extends State<FeePaymentsListPage> {
  final _studentRepo = StudentRepository();
  final _feeApi = GetFeePaymentsApi();

  List<Student> _students = [];
  Student? _selectedStudent;
  List<FeePayment> _payments = [];
  bool _loading = true;
  bool _loadingPayments = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    final students = await _studentRepo.getStudents();
    setState(() {
      _students = students;
      _selectedStudent = students.isNotEmpty ? students.first : null;
      _loading = false;
    });

    if (_selectedStudent != null) {
      await _loadPaymentsForStudent(_selectedStudent!);
    }
  }

  Future<void> _loadPaymentsForStudent(Student s) async {
    setState(() {
      _loadingPayments = true;
      _payments = [];
    });

    try {
      final list = await _feeApi.getPaymentsForStudent(s.id!);
      setState(() {
        _payments = list;
      });
    } catch (e) {
      print('Failed to fetch payments: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load payments: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingPayments = false;
        });
      }
    }
  }

  Future<void> _openReceiptPdf(int paymentId) async {
    final url = Uri.parse('http://localhost:8080/fee/receipt/$paymentId/pdf');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open receipt PDF')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fee Payments')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_students.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Fee Payments')),
        body: const Center(child: Text('No students found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Fee Payments')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Student dropdown
            DropdownButtonFormField<Student>(
              value: _selectedStudent,
              decoration: const InputDecoration(labelText: 'Student'),
              items: _students
                  .map(
                    (s) => DropdownMenuItem<Student>(
                      value: s,
                      child: Text('${s.name} (${s.className} ${s.section ?? ''})'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedStudent = value);
                _loadPaymentsForStudent(value);
              },
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _loadingPayments
                  ? const Center(child: CircularProgressIndicator())
                  : _payments.isEmpty
                      ? const Center(child: Text('No payments found.'))
                      : ListView.builder(
                          itemCount: _payments.length,
                          itemBuilder: (context, index) {
                            final p = _payments[index];
                            final dateText =
                                '${p.date.day}/${p.date.month}/${p.date.year}';

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                title: Text('₹${p.totalAmount.toStringAsFixed(2)}'),
                                subtitle: Text(
                                    'Date: $dateText • Method: ${p.method ?? '-'}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.picture_as_pdf),
                                  onPressed: () => _openReceiptPdf(p.id!),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
