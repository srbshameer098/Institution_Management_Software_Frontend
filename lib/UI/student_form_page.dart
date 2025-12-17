import 'package:flutter/material.dart';

import '../data/class_repository.dart';
import '../data/student_repository.dart';
import '../models/class_item.dart';
import '../models/student.dart';
import '../network/student_api.dart';
import '../sync/sync_service.dart';


class StudentFormPage extends StatefulWidget {
  final Student? initialStudent;

  const StudentFormPage({super.key, this.initialStudent});

  @override
  State<StudentFormPage> createState() => _StudentFormPageState();
}

class _StudentFormPageState extends State<StudentFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _admissionCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _parentCtrl;

  bool get isEdit => widget.initialStudent != null;

  final _classRepo = ClassRepository();
  List<ClassItem> _classes = [];
  ClassItem? _selectedClass;
final _repo = StudentRepository();
final _api = StudentApi();
final _sync = SyncService();

  @override
  void initState() {
    super.initState();

    final s = widget.initialStudent;
    _admissionCtrl = TextEditingController(text: s?.admissionNo ?? '');
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _phoneCtrl = TextEditingController(text: s?.phone ?? '');
    _parentCtrl = TextEditingController(text: s?.parentName ?? '');

    _loadClasses();
  }

  Future<void> _loadClasses() async {
    final list = await _classRepo.getClasses();

    ClassItem? preselected;

    if (isEdit && widget.initialStudent != null) {
      final s = widget.initialStudent!;
      for (final c in list) {
        if (c.name == s.className &&
            (c.section ?? '') == (s.section ?? '')) {
          preselected = c;
          break;
        }
      }
    }

    setState(() {
      _classes = list;
      _selectedClass = preselected ?? (list.isNotEmpty ? list.first : null);
    });
  }

  @override
  void dispose() {
    _admissionCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _parentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
  if (!_formKey.currentState!.validate()) return;

  final existing = widget.initialStudent;
  final now = DateTime.now();

  final className = _selectedClass?.name ?? existing?.className ?? '';
  final section = _selectedClass?.section ?? existing?.section ?? '';

  // Build Student model (no local DB ID yet if it's new)
  final student = Student(
    id: existing?.id,
    admissionNo: _admissionCtrl.text.trim(),
    name: _nameCtrl.text.trim(),
    className: className,
    section: section,
    phone: _phoneCtrl.text.trim(),
    parentName: _parentCtrl.text.trim(),
    admissionDate: existing?.admissionDate ?? now,
    syncStatus: 'PENDING',    // always pending until backend confirms
    serverId: existing?.serverId,
  );

  try {
    // 1️⃣ Send to backend first
    final json = await _api.createStudent(student);

    final serverId = json['id'] as int;

    // 2️⃣ Save to local DB with SYNCED status
    final syncedStudent = student.copyWith(
      serverId: serverId,
      syncStatus: 'SYNCED',
    );

    await _repo.insertOrUpdate(syncedStudent);

    // 3️⃣ Optional auto-sync after creation
    await _sync.syncAll();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Student saved & synced')),
    );

    Navigator.pop(context, syncedStudent);
  } catch (e) {
    print('Backend failed, storing locally as PENDING → $e');

    // 4️⃣ Store locally as PENDING (offline scenario)
    await _repo.insertOrUpdate(student);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved locally (offline). Will sync when online.'),
      ),
    );

    Navigator.pop(context, student);
  }
}

  @override
  Widget build(BuildContext context) {
    final isLoadingClasses = _classes.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Student' : 'Add Student'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _admissionCtrl,
                decoration: const InputDecoration(labelText: 'Admission No'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),

              const SizedBox(height: 12),

              if (isLoadingClasses)
                const Text(
                  'No classes loaded. Go to "Manage Classes" and add at least one.',
                  style: TextStyle(color: Colors.orange),
                )
              else
                DropdownButtonFormField<ClassItem>(
                  decoration:
                      const InputDecoration(labelText: 'Class & Section'),
                  value: _selectedClass,
                  items: _classes
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(
                              '${c.name}${c.section != null && c.section!.isNotEmpty ? ' - ${c.section}' : ''}'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedClass = value);
                  },
                ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextFormField(
                controller: _parentCtrl,
                decoration: const InputDecoration(labelText: 'Parent Name'),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Update' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
