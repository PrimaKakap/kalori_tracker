//lib/widgets/components/card/food_form_dialog.dart
import 'package:flutter/material.dart';
import '../../../models/food_item.dart';

class FoodFormDialog extends StatefulWidget {
  final FoodItem? existingFood;
  final String defaultCategory;
  final List<String> foodCategories;
  final List<String> mealTimes;
  final String Function(String category) defaultMealTimeResolver;
  final void Function(FoodItem food, bool logImmediately, String mealTime) onSave;

  const FoodFormDialog({
    super.key,
    this.existingFood,
    required this.defaultCategory,
    required this.foodCategories,
    required this.mealTimes,
    required this.defaultMealTimeResolver,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    FoodItem? existingFood,
    required String defaultCategory,
    required List<String> foodCategories,
    required List<String> mealTimes,
    required String Function(String category) defaultMealTimeResolver,
    required void Function(FoodItem food, bool logImmediately, String mealTime) onSave,
  }) {
    return showDialog(
      context: context,
      builder: (_) => FoodFormDialog(
        existingFood: existingFood,
        defaultCategory: defaultCategory,
        foodCategories: foodCategories,
        mealTimes: mealTimes,
        defaultMealTimeResolver: defaultMealTimeResolver,
        onSave: onSave,
      ),
    );
  }

  @override
  State<FoodFormDialog> createState() => _FoodFormDialogState();
}

class _FoodFormDialogState extends State<FoodFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _calCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _carbsCtrl;
  late final TextEditingController _fatCtrl;

  late String _selectedFoodCategory;
  late bool _logImmediately;
  late String _selectedMealTime;

  bool get _isEdit => widget.existingFood != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingFood;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _calCtrl = TextEditingController(
      text: existing != null ? existing.caloriesPer100g.toStringAsFixed(0) : '',
    );
    _proteinCtrl = TextEditingController(
      text: existing != null ? existing.proteinPer100g.toString() : '0',
    );
    _carbsCtrl = TextEditingController(
      text: existing != null ? existing.carbsPer100g.toString() : '0',
    );
    _fatCtrl = TextEditingController(
      text: existing != null ? existing.fatPer100g.toString() : '0',
    );

    _selectedFoodCategory = existing?.category ?? widget.defaultCategory;
    _logImmediately = !_isEdit;
    _selectedMealTime = widget.defaultMealTimeResolver(_selectedFoodCategory);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDrinkCategory = _selectedFoodCategory == 'Minuman';

    return AlertDialog(
      title: Text(_isEdit ? 'Edit Makanan / Minuman' : 'Tambah Makanan / Minuman Baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama (cth: Kopi Kapal Api)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedFoodCategory,
              decoration: const InputDecoration(
                labelText: 'Tipe Konsumsi',
                border: OutlineInputBorder(),
              ),
              items: widget.foodCategories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedFoodCategory = val;
                    _selectedMealTime = widget.defaultMealTimeResolver(val);
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _calCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isDrinkCategory
                    ? 'Kalori per Sajian / 100ml (kcal)'
                    : 'Kalori per Sajian / 100g (kcal)',
                hintText: 'Contoh: 100',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Protein (g)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _carbsCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Karbo (g)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _fatCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Lemak (g)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            if (!_isEdit) ...[
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Langsung catat ke konsumsi hari ini'),
                value: _logImmediately,
                onChanged: (val) => setState(() => _logImmediately = val ?? true),
              ),
              if (_logImmediately)
                DropdownButtonFormField<String>(
                  initialValue: _selectedMealTime,
                  decoration: const InputDecoration(
                    labelText: 'Waktu Makan',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.mealTimes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedMealTime = val);
                  },
                ),
            ],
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
            final cal = double.tryParse(_calCtrl.text.replaceAll(',', '.')) ?? -1;
            if (name.isEmpty || cal < 0) return;

            final food = FoodItem(
              id: widget.existingFood?.id,
              name: name,
              category: _selectedFoodCategory,
              caloriesPer100g: cal,
              proteinPer100g: double.tryParse(_proteinCtrl.text.replaceAll(',', '.')) ?? 0,
              carbsPer100g: double.tryParse(_carbsCtrl.text.replaceAll(',', '.')) ?? 0,
              fatPer100g: double.tryParse(_fatCtrl.text.replaceAll(',', '.')) ?? 0,
            );

            Navigator.pop(context);
            widget.onSave(food, _logImmediately, _selectedMealTime);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}