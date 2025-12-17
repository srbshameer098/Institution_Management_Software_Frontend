import 'package:flutter/material.dart';

import '../data/local_db.dart';
import '../data/student_repository.dart';
import '../data/attendance_repository.dart';
import '../data/class_repository.dart';

import '../models/attendence.dart';
import '../models/student.dart';
import '../models/class_item.dart';
import '../network/attendance_api.dart';
import '../sync/sync_service.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final _studentRepo = StudentRepository();
  final _attendanceRepo = AttendanceRepository();
  final _classRepo = ClassRepository();

  DateTime selectedDate = DateTime.now();

  List<ClassItem> _classes = [];
  ClassItem? _selectedClass; // null = All Classes

  List<Student> students = [];
  Map<int, String> attendanceMap = {}; // studentId -> 'P' or 'A'

  bool loading = false;

  final _attendanceApi = AttendanceApi();
  final _db = LocalDatabase.instance;
  bool _saving = false;

  final _syncService = SyncService();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _loadClasses();
    await _loadStudents();
  }

  Future<void> _loadClasses() async {
    final list = await _classRepo.getClasses();
    setState(() {
      _classes = list;
      // default is "All", so _selectedClass remains null
    });
  }

  Future<void> _loadStudents() async {
    setState(() => loading = true);

    final all = await _studentRepo.getStudents();

    if (_selectedClass == null) {
      // All classes
      students = all;
    } else {
      // Filter by selected class name + section
      students = all.where((s) {
        final matchesName = s.className == _selectedClass!.name;
        final matchesSection =
            (s.section ?? '') == (_selectedClass!.section ?? '');
        return matchesName && matchesSection;
      }).toList();
    }

    // Default everyone to Present
    attendanceMap = {
      for (var s in students)
        if (s.id != null) s.id!: 'P',
    };

    setState(() => loading = false);
  }

  Future<void> _save() async {
    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students to save attendance for.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final list = <Attendance>[];

      for (var s in students) {
        if (s.id == null) continue;

        final status = attendanceMap[s.id] ?? 'P'; // your toggle map
        list.add(
          Attendance(
            studentId: s.id!,
            date: selectedDate, // your selected date
            status: status,
            remarks: null, // or some remark if you add field
            syncStatus: 'PENDING',
            serverId: null,
          ),
        );
      }

      // 1) Save locally (replace for that date)
      await _attendanceRepo.replaceAttendanceForDate(selectedDate, list);

      // 2) Try to sync with backend immediately
      await _syncService.syncAttendance();

      // // 3) Optional: refresh dashboard summary (if you keep it on same page)
      // await _loadSummary(); // if you have such a method

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved & synced')),
      );
    } catch (e) {
      print('Save attendance error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save attendance: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Class dropdown
            DropdownButtonFormField<ClassItem?>(
              decoration: const InputDecoration(labelText: 'Class'),
              value: _selectedClass,
              items: [
                const DropdownMenuItem<ClassItem?>(
                  value: null,
                  child: Text('All Classes'),
                ),
                ..._classes.map(
                  (c) => DropdownMenuItem<ClassItem?>(
                    value: c,
                    child: Text(
                      '${c.name}'
                      '${c.section != null && c.section!.isNotEmpty ? ' - ${c.section}' : ''}',
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedClass = value);
                _loadStudents();
              },
            ),

            const SizedBox(height: 16),

            // Date picker
            Row(
              children: [
                Text('Date: $dateLabel'),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                      initialDate: selectedDate,
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                  child: const Text('Pick Date'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : students.isEmpty
                  ? const Center(child: Text('No students found.'))
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final st = students[index];
                        final current = attendanceMap[st.id] ?? 'P';
                        return ListTile(
                          title: Text(st.name),
                          subtitle: Text(
                            'Adm: ${st.admissionNo} | Class: ${st.className} ${st.section ?? ''}',
                          ),
                          trailing: ToggleButtons(
                            isSelected: [current == 'P', current == 'A'],
                            onPressed: (i) {
                              setState(() {
                                attendanceMap[st.id!] = i == 0 ? 'P' : 'A';
                              });
                            },
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('P'),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('A'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Attendance'),
            ),
          ],
        ),
      ),
    );
  }
}
