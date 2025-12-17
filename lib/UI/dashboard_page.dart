import 'package:flutter/material.dart';

import '../data/dashboard_repository.dart';
import '../network/receipt_pdf_service.dart';
import '../sync/sync_service.dart';
import 'attendance_page.dart';
import 'class_list_page.dart';
import 'fee_collection_page.dart';
import 'fee_heads_page.dart';
import 'fee_payments_list_page.dart';
import 'fee_report_page.dart';
import 'fee_structure_page.dart';
import 'reports_page.dart';
import 'staff_list_page.dart';
import 'student_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repo = DashboardRepository();

  DateTime _selectedDate = DateTime.now();
  int _totalStudents = 0;
  int _present = 0;
  int _absent = 0;
  double _todayCollection = 0.0;
  bool _loading = true;
  final _syncService = SyncService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    try {
      final total = await _repo.getTotalStudents();
      final summary = await _repo.getAttendanceSummary(_selectedDate);
      final collection = await _repo.getTodayCollection(_selectedDate);

      setState(() {
        _totalStudents = total;
        _present = summary['present'] ?? 0;
        _absent = summary['absent'] ?? 0;
        _todayCollection = collection;
      });
    } catch (e) {
      print('Dashboard load error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading dashboard: $e')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _load();
    }
  }

  void _openStudents() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StudentListPage()),
    ).then((_) => _load());
  }

  void _openAttendance() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AttendancePage()),
    ).then((_) => _load());
  }

  void _openClasses() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ClassListPage()),
    ).then((_) => _load());
  }

  void _openFeeHeads() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FeeHeadsPage()),
    ).then((_) => _load());
  }

  void _openFeeStructure() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FeeStructurePage()),
    ).then((_) => _load());
  }

  void _openFeeCollection() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FeeCollectionPage()),
    ).then((_) => _load());
  }

  void _openReports() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportsPage()),
    );
  }

  void _openStaff() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StaffListPage()),
    );
  }

  Future<void> _syncNow() async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Sync started...')));
    try {
      await _syncService.syncAll();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sync completed')));
      _load(); // reload dashboard numbers
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Date row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Date: $dateText',
                        style: const TextStyle(fontSize: 16),
                      ),
                      OutlinedButton(
                        onPressed: _pickDate,
                        child: const Text('Change Date'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Row 1: student & attendance summary
                  Row(
                    children: [
                      Expanded(
                        child: _DashboardCard(
                          title: 'Total Students',
                          value: _totalStudents.toString(),
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DashboardCard(
                          title: 'Present',
                          value: _present.toString(),
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DashboardCard(
                          title: 'Absent',
                          value: _absent.toString(),
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Row 2: Today's fee collection
                  Row(
                    children: [
                      Expanded(
                        child: _DashboardCard(
                          title: 'Today\'s Collection',
                          value: '₹${_todayCollection.toStringAsFixed(2)}',
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _openStudents,
                        icon: const Icon(Icons.people),
                        label: const Text('Manage Students'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openAttendance,
                        icon: const Icon(Icons.checklist),
                        label: const Text('Mark Attendance'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openClasses,
                        icon: const Icon(Icons.class_),
                        label: const Text('Manage Classes'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openFeeHeads,
                        icon: const Icon(Icons.attach_money),
                        label: const Text('Fee Heads'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openFeeStructure,
                        icon: const Icon(Icons.table_chart),
                        label: const Text('Fee Structure'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openFeeCollection,
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('Collect Fee'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openReports,
                        icon: const Icon(Icons.bar_chart),
                        label: const Text('Reports'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openStaff,
                        icon: const Icon(Icons.badge),
                        label: const Text('Staff'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _syncNow,
                        icon: const Icon(Icons.sync),
                        label: const Text('Sync Now'),
                      ),
                      ElevatedButton(
  onPressed: () {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FeeReportPage()),
    );
  },
  child: const Text('View Fee Report'),
),  ElevatedButton(
  onPressed: () {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FeePaymentsListPage()),
    );
  },
  child: const Text('View Fee Payments'),
)

                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
