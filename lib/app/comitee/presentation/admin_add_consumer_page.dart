import 'package:flutter/material.dart';

class AdminAddConsumerPage extends StatelessWidget {
  const AdminAddConsumerPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("add"));
  }
}
/*
class _AddConsumerSheet extends StatefulWidget {
  const _AddConsumerSheet({required this.onAdd});

  final void Function(ConsumerModel) onAdd;

  @override
  State<_AddConsumerSheet> createState() => _AddConsumerSheetState();
}

class _AddConsumerSheetState extends State<_AddConsumerSheet> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _meterCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _meterCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800)); // TODO: real API
    final newId =
        'WB-${(900 + DateTime.now().millisecond).toString().padLeft(5, '0')}';
    final consumer = ConsumerModel(
      id: newId,
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      meterNumber: _meterCtrl.text.trim(),
      lastReading: '0 L',
      outstandingDue: 0,
      isActive: true,
    );
    widget.onAdd(consumer);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        left: 20,
        right: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add New Consumer',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _ValidatedField(
              label: 'Full Name',
              controller: _nameCtrl,
              hint: 'e.g. Raman Upanya',
              icon: Icons.person_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            _ValidatedField(
              label: 'Address',
              controller: _addressCtrl,
              hint: 'e.g. Damak-1, Jhapa',
              icon: Icons.location_on_rounded,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Address is required'
                  : null,
            ),
            const SizedBox(height: 14),
            _ValidatedField(
              label: 'Meter Number',
              controller: _meterCtrl,
              hint: 'e.g. MT-1045',
              icon: Icons.speed_rounded,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Meter number is required'
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Add Consumer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValidatedField extends StatelessWidget {
  const _ValidatedField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
 */