//lib/widgets/components/card/meal_log_card.dart
import 'package:flutter/material.dart';
import '../../../models/meal_log.dart';

class MealLogCard extends StatelessWidget {
  final MealLog log;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const MealLogCard({
    super.key,
    required this.log,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final portion = log.gram / 100.0;
    final portionText = portion % 1 == 0
        ? '${portion.toStringAsFixed(0)} sajian'
        : '${portion.toStringAsFixed(1)} sajian';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        title: Text(
          log.foodName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${log.mealType} • $portionText'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${log.calories.toStringAsFixed(0)} kcal',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}