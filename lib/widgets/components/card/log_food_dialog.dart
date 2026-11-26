//lib/widgets/components/card/log_food_dialog.dart
import 'package:flutter/material.dart';
import '../../../models/food_item.dart';

class LogFoodDialog extends StatefulWidget {
  final FoodItem food;
  final List<String> mealTimes;
  final String initialMealTime;
  final void Function(String mealTime, double multiplier) onConfirm;

  const LogFoodDialog({
    super.key,
    required this.food,
    required this.mealTimes,
    required this.initialMealTime,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required FoodItem food,
    required List<String> mealTimes,
    required String initialMealTime,
    required void Function(String mealTime, double multiplier) onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (_) => LogFoodDialog(
        food: food,
        mealTimes: mealTimes,
        initialMealTime: initialMealTime,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<LogFoodDialog> createState() => _LogFoodDialogState();
}

class _LogFoodDialogState extends State<LogFoodDialog> {
  final TextEditingController _portionCtrl = TextEditingController(text: '1');
  late String _selectedMealTime;
  bool _isMeasuredMode = false;

  @override
  void initState() {
    super.initState();
    _selectedMealTime = widget.initialMealTime;
  }

  @override
  void dispose() {
    _portionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDrink = widget.food.category == 'Minuman';
    final rawInput = double.tryParse(_portionCtrl.text.replaceAll(',', '.')) ?? 0;
    final multiplier = _isMeasuredMode ? (rawInput / 100.0) : rawInput;
    final estimatedCal = widget.food.caloriesPer100g * multiplier;

    return AlertDialog(
      title: Text(widget.food.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isDrink
                  ? '${widget.food.category} • ${widget.food.caloriesPer100g.toStringAsFixed(0)} kcal / sajian (100ml)'
                  : '${widget.food.category} • ${widget.food.caloriesPer100g.toStringAsFixed(0)} kcal / sajian (100g)',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedMealTime,
              decoration: const InputDecoration(
                labelText: 'Waktu Makan',
                border: OutlineInputBorder(),
              ),
              items: widget.mealTimes
                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedMealTime = val);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(isDrink ? 'Per Sajian / Gelas' : 'Per Sajian / Bungkus'),
                  selected: !_isMeasuredMode,
                  backgroundColor: const Color(0xFFE4EAE8),
                  selectedColor: const Color(0xFFCDE8E0),
                  side: BorderSide(
                    color: !_isMeasuredMode ? Colors.teal.shade700 : Colors.grey.shade400,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _isMeasuredMode = false;
                      _portionCtrl.text = '1';
                    });
                  },
                ),
                ChoiceChip(
                  label: Text(isDrink ? 'Per ml' : 'Per Gram'),
                  selected: _isMeasuredMode,
                  backgroundColor: const Color(0xFFE4EAE8),
                  selectedColor: const Color(0xFFCDE8E0),
                  side: BorderSide(
                    color: _isMeasuredMode ? Colors.teal.shade700 : Colors.grey.shade400,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _isMeasuredMode = true;
                      _portionCtrl.text = '100';
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _portionCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _isMeasuredMode
                    ? (isDrink ? 'Volume (ml)' : 'Berat (gram)')
                    : (isDrink ? 'Jumlah Sajian / Gelas' : 'Jumlah Sajian / Bungkus'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Perkiraan masuk: ${estimatedCal.toStringAsFixed(0)} kcal',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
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
          onPressed: multiplier <= 0
              ? null
              : () {
                  Navigator.pop(context);
                  widget.onConfirm(_selectedMealTime, multiplier);
                },
          child: const Text('Simpan ke Hari Ini'),
        ),
      ],
    );
  }
}