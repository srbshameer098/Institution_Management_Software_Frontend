import 'package:flutter/material.dart';

import '../data/staff_repository.dart';
import '../models/staff.dart';
import 'staff_form_page.dart';

class StaffListPage extends StatefulWidget {
  const StaffListPage({super.key});

  @override
  State<StaffListPage> createState() => _StaffListPageState();
}

class _StaffListPageState extends State<StaffListPage> {
  final _repo = StaffRepository();
  late Future<List<Staff>> _futureStaff;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _futureStaff = _repo.getStaff();
    });
  }

  Future<void> _addStaff() async {
  final result = await Navigator.push<Staff?>(
    context,
    MaterialPageRoute(
      builder: (_) => const StaffFormPage(),
    ),
  );

  // Form already saved to DB + backend.
  // If result != null, just reload list (no extra insert).
  if (result != null) {
    _load();
  }
}
Future<void> _editStaff(Staff s) async {
  final result = await Navigator.push<Staff?>(
    context,
    MaterialPageRoute(
      builder: (_) => StaffFormPage(initial: s),
    ),
  );

  // Same: form handles update, we just refresh.
  if (result != null) {
    _load();
  }
  }

  Future<void> _deleteStaff(Staff s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Staff'),
        content: Text('Are you sure you want to delete ${s.name}?'),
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

    if (confirmed == true && s.id != null) {
      await _repo.deleteStaff(s.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff')),
      body: FutureBuilder<List<Staff>>(
        future: _futureStaff,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final staffList = snapshot.data!;
          if (staffList.isEmpty) {
            return const Center(child: Text('No staff added yet.'));
          }

          return ListView.builder(
            itemCount: staffList.length,
            itemBuilder: (context, index) {
              final s = staffList[index];
              return ListTile(
                title: Text('${s.name} (${s.role ?? 'No role'})'),
                subtitle: Text(
                    'Phone: ${s.phone ?? '-'} | Status: ${s.status}'),
                onTap: () => _editStaff(s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteStaff(s),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addStaff,
        child: const Icon(Icons.add),
      ),
    );
  }
}
