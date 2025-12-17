import 'package:flutter/material.dart';

import '../data/class_repository.dart';
import '../models/class_item.dart';
import 'class_form_page.dart';

class ClassListPage extends StatefulWidget {
  const ClassListPage({super.key});

  @override
  State<ClassListPage> createState() => _ClassListPageState();
}

class _ClassListPageState extends State<ClassListPage> {
  final _repo = ClassRepository();
  late Future<List<ClassItem>> _futureClasses;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _futureClasses = _repo.getClasses();
    });
  }

  Future<void> _addClass() async {
    final result = await Navigator.push<ClassItem?>(
      context,
      MaterialPageRoute(builder: (_) => const ClassFormPage()),
    );
    if (result != null) {
      await _repo.addClass(result);
      _load();
    }
  }

  Future<void> _delete(ClassItem c) async {
    await _repo.deleteClass(c.id!);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Classes')),
      body: FutureBuilder<List<ClassItem>>(
        future: _futureClasses,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final classes = snapshot.data!;
          if (classes.isEmpty) {
            return const Center(child: Text('No classes added yet'));
          }

          return ListView.builder(
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final c = classes[index];
              return ListTile(
                title: Text('${c.name} ${c.section ?? ''}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _delete(c),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addClass,
        child: const Icon(Icons.add),
      ),
    );
  }
}
