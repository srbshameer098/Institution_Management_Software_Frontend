import 'package:flutter/material.dart';

import '../data/class_repository.dart';
import '../data/fee_head_repository.dart';
import '../data/fee_structure_repository.dart';

import '../models/class_item.dart';
import '../models/fee_head.dart';
import '../models/fee_structure.dart';

class FeeStructurePage extends StatefulWidget {
  const FeeStructurePage({super.key});

  @override
  State<FeeStructurePage> createState() => _FeeStructurePageState();
}

class _FeeStructurePageState extends State<FeeStructurePage> {
  final _classRepo = ClassRepository();
  final _feeHeadRepo = FeeHeadRepository();
  final _feeStructureRepo = FeeStructureRepository();

  List<ClassItem> _classes = [];
  ClassItem? _selectedClass;

  List<FeeHead> _feeHeads = [];

  /// feeHeadId -> controller for amount
  final Map<int, TextEditingController> _amountControllers = {};

  /// feeHeadId -> existing FeeStructure row (if editing)
  final Map<int, FeeStructure> _existingStructureByHead = {};

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _loading = true);

    final classes = await _classRepo.getClasses();
    final heads = await _feeHeadRepo.getFeeHeads();

    setState(() {
      _classes = classes;
      _feeHeads = heads;
      _selectedClass = classes.isNotEmpty ? classes.first : null;
    });

    // Only load structure if we have at least a class
    if (_selectedClass != null) {
      await _loadStructureForClass(_selectedClass!.id!);
    }

    setState(() => _loading = false);
  }

  Future<void> _loadStructureForClass(int classId) async {
    setState(() => _loading = true);

    // Clear old controllers
    for (final c in _amountControllers.values) {
      c.dispose();
    }
    _amountControllers.clear();
    _existingStructureByHead.clear();

    // Get existing structure rows for this class
    final structures = await _feeStructureRepo.getForClass(classId);

    // Map existing by feeHeadId
    for (final fs in structures) {
      _existingStructureByHead[fs.feeHeadId] = fs;
    }

    // For every fee head, create controller with existing amount or empty
    for (final head in _feeHeads) {
      final existing = _existingStructureByHead[head.id];
      final ctrl = TextEditingController(
        text: existing != null ? existing.amount.toStringAsFixed(0) : '',
      );
      _amountControllers[head.id!] = ctrl;
    }

    setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in _amountControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a class first.')),
      );
      return;
    }

    final classId = _selectedClass!.id!;

    for (final head in _feeHeads) {
      final ctrl = _amountControllers[head.id]!;
      final text = ctrl.text.trim();

      if (text.isEmpty) {
        // We could optionally delete existing structure row if amount is cleared.
        // For now, ignore empty → structure not created/updated.
        continue;
      }

      final amount = double.tryParse(text) ?? 0;
      if (amount <= 0) continue;

      final existing = _existingStructureByHead[head.id];

      final fs = FeeStructure(
        id: existing?.id,
        classId: classId,
        feeHeadId: head.id!,
        amount: amount,
      );

      await _feeStructureRepo.addOrUpdate(fs);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fee structure saved for class')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fee Structure')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? const Center(
                  child: Text('No classes found. Add classes first.'),
                )
              : _feeHeads.isEmpty
                  ? const Center(
                      child: Text('No fee heads found. Add fee heads first.'),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<ClassItem>(
                            decoration:
                                const InputDecoration(labelText: 'Class'),
                            value: _selectedClass,
                            items: _classes
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      '${c.name}'
                                      '${c.section != null && c.section!.isNotEmpty ? ' - ${c.section}' : ''}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _selectedClass = value);
                              _loadStructureForClass(value.id!);
                            },
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Amounts per Fee Head',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Expanded(
                            child: ListView.builder(
                              itemCount: _feeHeads.length,
                              itemBuilder: (context, index) {
                                final head = _feeHeads[index];
                                final ctrl = _amountControllers[head.id]!;
                                return ListTile(
                                  title: Text(head.name),
                                  trailing: SizedBox(
                                    width: 120,
                                    child: TextField(
                                      controller: ctrl,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        signed: false,
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        labelText: 'Amount',
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          ElevatedButton(
                            onPressed: _save,
                            child: const Text('Save Structure'),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
