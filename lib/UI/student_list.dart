import 'package:flutter/material.dart';

import '../data/student_repository.dart';
import '../models/student.dart';

import 'student_form_page.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  final _repo = StudentRepository();
  late Future<List<Student>> _futureStudents;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _futureStudents = _repo.getStudents();
    });
  }

  Future<void> _addStudent() async {
    final result = await Navigator.push<Student?>(
      context,
      MaterialPageRoute(
        builder: (_) => const StudentFormPage(),
      ),
    );

    // If a student was created/updated in the form, just reload list
    if (result != null) {
      _load();
    }
  }

  Future<void> _editStudent(Student student) async {
    final result = await Navigator.push<Student?>(
      context,
      MaterialPageRoute(
        builder: (_) => StudentFormPage(initialStudent: student),
      ),
    );

    if (result != null) {
      _load();
    }
  }


    Future<void> _deleteStudent(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete student'),
        content: Text('Are you sure you want to delete ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && student.id != null) {
      await _repo.deleteStudent(student.id!);
      _load();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
      ),
      body: FutureBuilder<List<Student>>(
        future: _futureStudents,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final students = snapshot.data!;
          if (students.isEmpty) {
            return const Center(child: Text('No students added yet'));
          }
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final s = students[index];
              return ListTile(
                title: Text('${s.name} (${s.className}-${s.section})'),
                subtitle: Text(
                    'Adm No: ${s.admissionNo} • Sync: ${s.syncStatus}'),
                onTap: () => _editStudent(s), // EDIT on tap
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _deleteStudent(s),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addStudent,
        child: const Icon(Icons.add),
      ),
    );
  }
}
