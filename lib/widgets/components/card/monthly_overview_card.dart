//lib/widgets/components/card/monthly_overview_card.dart
import 'package:flutter/material.dart';

class MonthlyOverviewCard extends StatelessWidget {
  final int loggedDaysCount;
  final int totalDaysInMonth;
  final double averageCalories;
  final double targetCalories;

  const MonthlyOverviewCard({
    super.key,
    required this.loggedDaysCount,
    required this.totalDaysInMonth,
    required this.averageCalories,
    required this.targetCalories,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _OverviewMetric(
              label: 'Hari Tercatat',
              value: '$loggedDaysCount / $totalDaysInMonth hari',
              color: primary,
            ),
            Container(width: 1, height: 32, color: Colors.grey.shade300),
            _OverviewMetric(
              label: 'Rata-rata / Hari',
              value: loggedDaysCount > 0 ? '${averageCalories.toStringAsFixed(0)} kcal' : '-',
              color: averageCalories > targetCalories ? Colors.red.shade600 : Colors.teal.shade700,
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _OverviewMetric({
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
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}