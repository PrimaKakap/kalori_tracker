import 'package:flutter/material.dart';
import '../../../models/food_item.dart';

class FoodItemCard extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FoodItemCard({
    super.key,
    required this.food,
    required this.onTap,
    required this.onQuickAdd,
    required this.onEdit,
    required this.onDelete,
  });

  Color _categoryBadgeColor(String category) {
    switch (category) {
      case 'Makanan Berat':
        return Colors.orange.shade800;
      case 'Makanan Ringan':
        return Colors.purple.shade700;
      case 'Minuman':
        return Colors.blue.shade700;
      default:
        return Colors.teal.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _categoryBadgeColor(food.category);

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        title: Row(
          children: [
            Expanded(
              child: Text(
                food.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                food.category,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: badgeColor,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${food.caloriesPer100g.toStringAsFixed(0)} kcal / sajian • '
            'P: ${food.proteinPer100g}g | K: ${food.carbsPer100g}g | L: ${food.fatPer100g}g',
            style: const TextStyle(fontSize: 12),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Tambah 1 Sajian Sekarang',
              icon: const Icon(Icons.add_box, color: Colors.green),
              onPressed: onQuickAdd,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit Label')),
                PopupMenuItem(value: 'delete', child: Text('Hapus dari Daftar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}