import 'package:flutter/material.dart';

import '../data/student_repository.dart';
import '../data/class_repository.dart';
import '../data/fee_head_repository.dart';
import '../data/fee_structure_repository.dart';
import '../data/fee_payment_repository.dart';

import '../models/student.dart';
import '../models/class_item.dart';
import '../models/fee_head.dart';
import '../models/fee_structure.dart';
import '../models/fee_payment.dart';
import '../models/fee_payment_item.dart';
import '../network/fee_payments_api.dart';

class FeeCollectionPage extends StatefulWidget {
  const FeeCollectionPage({super.key});

  @override
  State<FeeCollectionPage> createState() => _FeeCollectionPageState();
}

class _FeeCollectionPageState extends State<FeeCollectionPage> {
  final _studentRepo = StudentRepository();
  final _classRepo = ClassRepository();
  final _feeHeadRepo = FeeHeadRepository();
  final _feeStructureRepo = FeeStructureRepository();
  final _paymentRepo = FeePaymentRepository();

  List<Student> _students = [];
  List<ClassItem> _classes = [];
  List<FeeHead> _feeHeads = [];

  Student? _selectedStudent;
  ClassItem? _studentClass;

  DateTime _selectedDate = DateTime.now();
  String _paymentMethod = 'Cash';
  final _notesCtrl = TextEditingController();

  bool _loading = true;
  bool _loadingStructure = false;

  /// One row per fee head used in structure
  final List<_FeeRow> _rows = [];

  final _feeApi = FeePaymentsApi();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _loading = true);

    final students = await _studentRepo.getStudents();
    final classes = await _classRepo.getClasses();
    final heads = await _feeHeadRepo.getFeeHeads();

    setState(() {
      _students = students;
      _classes = classes;
      _feeHeads = heads;
      _selectedStudent = students.isNotEmpty ? students.first : null;
    });

    if (_selectedStudent != null) {
      await _loadStructureForStudent(_selectedStudent!);
    }

    setState(() => _loading = false);
  }

  /// Find class row for the student and then load fee structure
  Future<void> _loadStructureForStudent(Student student) async {
    setState(() {
      _loadingStructure = true;
      _rows.clear();
    });

    // Find class row matching student's className + section
    ClassItem? cls;
    for (final c in _classes) {
      if (c.name == student.className &&
          (c.section ?? '') == (student.section ?? '')) {
        cls = c;
        break;
      }
    }

    if (cls == null) {
      setState(() {
        _studentClass = null;
        _loadingStructure = false;
      });
      return;
    }

    _studentClass = cls;

    // Load fee structure rows for this class
    final structures = await _feeStructureRepo.getForClass(cls.id!);

    final headById = {for (final h in _feeHeads) h.id!: h};

    for (final fs in structures) {
      final head = headById[fs.feeHeadId];
      if (head == null) continue;

      final ctrl = TextEditingController(
        text: fs.amount.toStringAsFixed(0),
      );

      _rows.add(
        _FeeRow(
          head: head,
          structureAmount: fs.amount,
          controller: ctrl,
        ),
      );
    }

    setState(() {
      _loadingStructure = false;
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    for (final r in _rows) {
      r.controller.dispose();
    }
    super.dispose();
  }

  double _computeTotal() {
    double total = 0;
    for (final row in _rows) {
      final text = row.controller.text.trim();
      if (text.isEmpty) continue;
      final value = double.tryParse(text) ?? 0;
      if (value > 0) total += value;
    }
    return total;
  }

  Future<void> _savePayment() async {
  if (_selectedStudent == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a student.')),
    );
    return;
    
  }

  if (_rows.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No fee structure found for this student’s class.'),
      ),
    );
    return;
  }

  final total = _computeTotal();
  if (total <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enter at least one positive amount.')),
    );
    return;
  }

  // Build local payment model (for SQLite)
  final payment = FeePayment(
    studentId: _selectedStudent!.id!, // for now use local id
    totalAmount: total,
    date: _selectedDate,
    method: _paymentMethod,
    notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
  );

  // Build local items + API items
  final items = <FeePaymentItem>[];
  final apiItems = <FeeItemInput>[];

  for (final row in _rows) {
    final text = row.controller.text.trim();
    if (text.isEmpty) continue;

    final value = double.tryParse(text) ?? 0;
    if (value <= 0) continue;

    // local storage
    items.add(
      FeePaymentItem(
        paymentId: 0, // will be replaced in repository
        feeHeadId: row.head.id!,
        amount: value,
      ),
    );

    // backend API item
    apiItems.add(
      FeeItemInput(
        feeHeadId: row.head.id!,
        amount: value,
      ),
    );
  }

  if (apiItems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enter at least one positive amount.')),
    );
    return;
  }

  try {
    // 1️⃣ Send to backend (Go)
    final backendRes = await _feeApi.createFeePayment(
      studentId: _selectedStudent!.id!, // backend student_id
      date: _selectedDate,
      method: _paymentMethod,
      notes: _notesCtrl.text.trim(),
      items: apiItems,
    );
    print('Backend fee payment created: $backendRes');

    // 2️⃣ Save locally in SQLite (existing logic)
    await _paymentRepo.recordPayment(payment, items);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment saved & synced to server')),
    );

    // Optionally clear entered amounts
    // for (final row in _rows) {
    //   row.controller.text = '';
    // }
  } catch (e) {
    print('Error saving fee payment: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to save payment: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return  Scaffold(
        appBar: AppBar(title: Text('Collect Fee')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_students.isEmpty) {
      return  Scaffold(
        appBar: AppBar(title: Text('Collect Fee')),
        body: Center(child: Text('No students found. Add students first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Collect Fee')),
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
                      child: Text(
                          '${s.name} (${s.className} ${s.section ?? ''})'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedStudent = value;
                });
                _loadStructureForStudent(value);
              },
            ),

            const SizedBox(height: 12),

            // Class info
            Row(
              children: [
                const Text('Class: ',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(
                  _studentClass != null
                      ? '${_studentClass!.name} ${_studentClass!.section ?? ''}'
                      : 'No class mapping / no fee structure',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Date + Method row
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Text('Date: '),
                      Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            initialDate: _selectedDate,
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _paymentMethod,
                    decoration:
                        const InputDecoration(labelText: 'Payment Method'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Cash',
                        child: Text('Cash'),
                      ),
                      DropdownMenuItem(
                        value: 'UPI',
                        child: Text('UPI'),
                      ),
                      DropdownMenuItem(
                        value: 'Card',
                        child: Text('Card'),
                      ),
                      DropdownMenuItem(
                        value: 'Other',
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _paymentMethod = v);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: _loadingStructure
                  ? const Center(child: CircularProgressIndicator())
                  : _rows.isEmpty
                      ? const Center(
                          child: Text('No fee structure for this class.'),
                        )
                      : ListView.builder(
                          itemCount: _rows.length,
                          itemBuilder: (context, index) {
                            final row = _rows[index];
                            return ListTile(
                              title: Text(row.head.name),
                              subtitle:
                                  Text('Structure: ${row.structureAmount}'),
                              trailing: SizedBox(
                                width: 120,
                                child: TextField(
                                  controller: row.controller,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'Pay',
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),

            const SizedBox(height: 8),

            // Total + Notes + Save button
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total: ₹${_computeTotal().toStringAsFixed(2)}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _savePayment,
              child: const Text('Save Payment'),
            )
          ],
        ),
      ),
    );
  }
}

/// Internal helper row model
class _FeeRow {
  final FeeHead head;
  final double structureAmount;
  final TextEditingController controller;

  _FeeRow({
    required this.head,
    required this.structureAmount,
    required this.controller,
  });
}
