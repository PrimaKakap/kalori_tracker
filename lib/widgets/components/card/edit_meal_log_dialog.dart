//lib/widgets/components/card/edit_meal_log_dialog.dart
import 'package:flutter/material.dart';
import '../../../models/meal_log.dart';

class EditMealLogDialog extends StatefulWidget {
  final MealLog log;
  final ValueChanged<MealLog> onUpdate;

  const EditMealLogDialog({
    super.key,
    required this.log,
    required this.onUpdate,
  });

  static Future<void> show(
    BuildContext context, {
    required MealLog log,
    required ValueChanged<MealLog> onUpdate,
  }) {
    return showDialog(
      context: context,
      builder: (_) => EditMealLogDialog(log: log, onUpdate: onUpdate),
    );
  }

  @override
  State<EditMealLogDialog> createState() => _EditMealLogDialogState();
}

class _EditMealLogDialogState extends State<EditMealLogDialog> {
  late final TextEditingController _portionCtrl;

  @override
  void initState() {
    super.initState();
    final currentPortion = widget.log.gram / 100.0;
    _portionCtrl = TextEditingController(
      text: currentPortion % 1 == 0
          ? currentPortion.toStringAsFixed(0)
          : currentPortion.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _portionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.log;
    final currentPortion = log.gram / 100.0;
    final calPerPortion = currentPortion > 0 ? (log.calories / currentPortion) : log.calories;
    final proPerPortion = currentPortion > 0 ? (log.protein / currentPortion) : log.protein;
    final carbPerPortion = currentPortion > 0 ? (log.carbs / currentPortion) : log.carbs;
    final fatPerPortion = currentPortion > 0 ? (log.fat / currentPortion) : log.fat;

    return AlertDialog(
      title: Text('Edit ${log.foodName}'),
      content: TextField(
        controller: _portionCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Jumlah Sajian / Porsi (1 = 100g/ml)',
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
            final newPortion = double.tryParse(_portionCtrl.text.replaceAll(',', '.')) ?? 0;
            if (newPortion <= 0) return;

            final updatedLog = MealLog(
              id: log.id,
              foodName: log.foodName,
              mealType: log.mealType,
              gram: newPortion * 100.0,
              calories: calPerPortion * newPortion,
              protein: proPerPortion * newPortion,
              carbs: carbPerPortion * newPortion,
              fat: fatPerPortion * newPortion,
              date: log.date,
            );

            Navigator.pop(context);
            widget.onUpdate(updatedLog);
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}