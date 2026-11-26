import 'package:flutter/material.dart';

class TargetCalorieDialog extends StatefulWidget {
  final double currentTarget;
  final ValueChanged<double> onSave;

  const TargetCalorieDialog({
    super.key,
    required this.currentTarget,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required double currentTarget,
    required ValueChanged<double> onSave,
  }) {
    return showDialog(
      context: context,
      builder: (_) => TargetCalorieDialog(
        currentTarget: currentTarget,
        onSave: onSave,
      ),
    );
  }

  @override
  State<TargetCalorieDialog> createState() => _TargetCalorieDialogState();
}

class _TargetCalorieDialogState extends State<TargetCalorieDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.currentTarget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Batas Kalori Harian'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Target Batas Kalori (kcal)',
          hintText: 'Contoh: 2000',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final newTarget = double.tryParse(_ctrl.text);
            if (newTarget != null && newTarget > 0) {
              Navigator.pop(context);
              widget.onSave(newTarget);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}