import 'package:flutter/material.dart';

import '../models/fee_head.dart';

class FeeHeadFormPage extends StatefulWidget {
  const FeeHeadFormPage({super.key});

  @override
  State<FeeHeadFormPage> createState() => _FeeHeadFormPageState();
}

class _FeeHeadFormPageState extends State<FeeHeadFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final head = FeeHead(name: _nameCtrl.text.trim());
    Navigator.pop(context, head);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Fee Head')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fee Head Name',
                  hintText: 'e.g. Tuition, Bus Fee, Exam Fee',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
