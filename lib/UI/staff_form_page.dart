import 'package:flutter/material.dart';

import '../data/staff_repository.dart';
import '../models/staff.dart';
import '../network/staff_api.dart';
import '../sync/sync_service.dart';

class StaffFormPage extends StatefulWidget {
  final Staff? initial;

  const StaffFormPage({super.key, this.initial});

  @override
  State<StaffFormPage> createState() => _StaffFormPageState();
}

class _StaffFormPageState extends State<StaffFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _salaryCtrl;

  DateTime? _joinDate;
  String _status = 'ACTIVE';

  bool get isEdit => widget.initial != null;

final _staffRepo = StaffRepository();
final _staffApi = StaffApi();
final _sync = SyncService(); // optional

  @override
  void initState() {
    super.initState();
    final s = widget.initial;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _roleCtrl = TextEditingController(text: s?.role ?? '');
    _phoneCtrl = TextEditingController(text: s?.phone ?? '');
    _emailCtrl = TextEditingController(text: s?.email ?? '');
    _addressCtrl = TextEditingController(text: s?.address ?? '');
    _salaryCtrl =
        TextEditingController(text: s?.salary != null ? s!.salary!.toString() : '');
    _joinDate = s?.joinDate ?? DateTime.now();
    _status = s?.status ?? 'ACTIVE';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickJoinDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _joinDate ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() => _joinDate = picked);
    }
  }

Future<void> _save() async {
  if (!_formKey.currentState!.validate()) return;

  final existing = widget.initial;
  final now = DateTime.now();

  final staff = Staff(
    id: existing?.id,
    name: _nameCtrl.text.trim(),
    role: _roleCtrl.text.trim(),
    phone: _phoneCtrl.text.trim(),
    email: _emailCtrl.text.trim(),
    address: _addressCtrl.text.trim(),
    salary: double.tryParse(_salaryCtrl.text.trim()) ?? 0,
    joinDate: existing?.joinDate ?? now,
    status: existing?.status ?? 'ACTIVE',
    syncStatus: 'PENDING',
    serverId: existing?.serverId,
  );

  try {
    final json = await _staffApi.createStaff(staff);
    final serverId = json['id'] as int;

    final synced = staff.copyWith(
      serverId: serverId,
      syncStatus: 'SYNCED',
    );

    await _staffRepo.insertOrUpdate(synced);
    await _sync.syncAll(); // optional

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Staff saved & synced')),
    );

    Navigator.pop(context, synced);
  } catch (e) {
    print('Failed to sync staff, saving local only: $e');

    await _staffRepo.insertOrUpdate(staff);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saved locally (offline). Will sync later.'),
      ),
    );

    Navigator.pop(context, staff);
  }
}

  @override
  Widget build(BuildContext context) {
    final joinDateLabel = _joinDate == null
        ? 'Select date'
        : '${_joinDate!.day}/${_joinDate!.month}/${_joinDate!.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Staff' : 'Add Staff'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _roleCtrl,
                decoration:
                    const InputDecoration(labelText: 'Role (e.g. Teacher)'),
              ),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextFormField(
                controller: _addressCtrl,
                decoration: const InputDecoration(labelText: 'Address'),
                maxLines: 2,
              ),
              TextFormField(
                controller: _salaryCtrl,
                decoration: const InputDecoration(labelText: 'Salary'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Join Date: '),
                  Text(joinDateLabel),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _pickJoinDate,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(
                    value: 'ACTIVE',
                    child: Text('ACTIVE'),
                  ),
                  DropdownMenuItem(
                    value: 'INACTIVE',
                    child: Text('INACTIVE'),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _status = v);
                },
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
