//lib/widgets/calorie_summary_card.dart
import 'package:flutter/material.dart';

class CalorieSummaryCard extends StatelessWidget {
  final double targetCalories;
  final double consumedCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final VoidCallback onEditTarget;

  const CalorieSummaryCard({
    super.key,
    required this.targetCalories,
    required this.consumedCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.onEditTarget,
  });

  @override
  Widget build(BuildContext context) {
    final double remaining = targetCalories - consumedCalories;
    final bool isOver = remaining < 0;
    final double progress = targetCalories > 0
        ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
        : 0.0;

    Color statusColor = Colors.green.shade600;
    if (isOver) {
      statusColor = Colors.red.shade600;
    } else if (progress >= 0.85) {
      statusColor = Colors.orange.shade700;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ringkasan Kalori Harian',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                InkWell(
                  onTap: onEditTarget,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 16, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Atur Batas',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatColumn(
                  label: 'Konsumsi',
                  value: '${consumedCalories.toStringAsFixed(0)} kcal',
                  color: Colors.blue.shade700,
                ),
                _StatColumn(
                  label: 'Batas Baik',
                  value: '${targetCalories.toStringAsFixed(0)} kcal',
                  color: Colors.grey.shade800,
                ),
                _StatColumn(
                  label: isOver ? 'Melebihi' : 'Sisa Aman',
                  value: '${remaining.abs().toStringAsFixed(0)} kcal',
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MacroChip(label: 'Protein', value: '${totalProtein.toStringAsFixed(1)}g'),
                _MacroChip(label: 'Karbo', value: '${totalCarbs.toStringAsFixed(1)}g'),
                _MacroChip(label: 'Lemak', value: '${totalFat.toStringAsFixed(1)}g'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;

  const _MacroChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      ],
    );
  }
}