import 'package:flutter/material.dart';

import '../data/fee_head_repository.dart';
import '../models/fee_head.dart';
import 'fee_head_form_page.dart';

class FeeHeadsPage extends StatefulWidget {
  const FeeHeadsPage({super.key});

  @override
  State<FeeHeadsPage> createState() => _FeeHeadsPageState();
}

class _FeeHeadsPageState extends State<FeeHeadsPage> {
  final _repo = FeeHeadRepository();
  late Future<List<FeeHead>> _futureHeads;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _futureHeads = _repo.getFeeHeads();
    });
  }

  Future<void> _addHead() async {
    final result = await Navigator.push<FeeHead?>(
      context,
      MaterialPageRoute(builder: (_) => const FeeHeadFormPage()),
    );

    if (result != null) {
      await _repo.addFeeHead(result);
      _load();
    }
  }

  Future<void> _deleteHead(FeeHead head) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete fee head'),
        content: Text('Are you sure you want to delete "${head.name}"?'),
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

    if (confirmed == true && head.id != null) {
      await _repo.deleteFeeHead(head.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fee Heads')),
      body: FutureBuilder<List<FeeHead>>(
        future: _futureHeads,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final heads = snapshot.data!;
          if (heads.isEmpty) {
            return const Center(child: Text('No fee heads added yet'));
          }

          return ListView.builder(
            itemCount: heads.length,
            itemBuilder: (context, index) {
              final h = heads[index];
              return ListTile(
                title: Text(h.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteHead(h),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addHead,
        child: const Icon(Icons.add),
      ),
    );
  }
}
