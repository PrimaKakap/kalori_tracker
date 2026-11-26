//lib/widgets/components/card/user_biodata_dialog.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/user_profile.dart';

class UserBiodataDialog extends StatefulWidget {
  final UserProfile profile;
  final ValueChanged<UserProfile> onSave;

  const UserBiodataDialog({
    super.key,
    required this.profile,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required UserProfile profile,
    required ValueChanged<UserProfile> onSave,
  }) {
    return showDialog(
      context: context,
      builder: (_) => UserBiodataDialog(profile: profile, onSave: onSave),
    );
  }

  @override
  State<UserBiodataDialog> createState() => _UserBiodataDialogState();
}

class _UserBiodataDialogState extends State<UserBiodataDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late bool _isMale;
  late DateTime _birthDate;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _heightCtrl = TextEditingController(text: widget.profile.heightCm.toStringAsFixed(0));
    _weightCtrl = TextEditingController(text: widget.profile.weightKg.toStringAsFixed(1));
    _isMale = widget.profile.isMale;
    _birthDate = widget.profile.birthDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Data Pengguna (BMR)'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Laki-laki')),
                    selected: _isMale,
                    onSelected: (_) => setState(() => _isMale = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Perempuan')),
                    selected: !_isMale,
                    onSelected: (_) => setState(() => _isMale = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _heightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Tinggi (cm)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Berat (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _birthDate,
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _birthDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Lahir',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(DateFormat('dd MMMM yyyy').format(_birthDate)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            final height = double.tryParse(_heightCtrl.text.replaceAll(',', '.')) ?? 0;
            final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.')) ?? 0;
            if (name.isEmpty || height <= 0 || weight <= 0) return;

            Navigator.pop(context);
            widget.onSave(
              widget.profile.copyWith(
                name: name,
                isMale: _isMale,
                heightCm: height,
                weightKg: weight,
                birthDate: _birthDate,
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}