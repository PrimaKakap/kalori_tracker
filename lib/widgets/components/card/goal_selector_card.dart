//lib/widgets/components/card/goal_selector_card.dart
import 'package:flutter/material.dart';
import '../../../models/user_profile.dart';

class GoalSelectorCard extends StatelessWidget {
  final UserProfile profile;
  final void Function(String goal, double adjustment) onGoalChanged;

  const GoalSelectorCard({
    super.key,
    required this.profile,
    required this.onGoalChanged,
  });

  static const List _goalOptions = [
    {
      'title': 'Menjaga berat badan',
      'desc': 'Makan sesuai jumlah TDEE.',
    },
    {
      'title': 'Menurunkan berat badan',
      'desc': 'Kurangi sekitar 300–500 kkal/hari dari TDEE.',
    },
    {
      'title': 'Menaikkan berat badan',
      'desc': 'Tambah kalori secara bertahap di atas TDEE disertai asupan gizi seimbang.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final showAdjustment = profile.goal != 'Menjaga berat badan';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Goals Target Kalori',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._goalOptions.map((item) {
              final title = item['title']!;
              final desc = item['desc']!;
              final isSelected = profile.goal == title;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? primary : Colors.grey.shade300,
                    width: isSelected ? 1.6 : 1,
                  ),
                  color: isSelected ? primary.withValues(alpha: 0.06) : null,
                ),
                child: ListTile(
                  onTap: () => onGoalChanged(title, profile.calorieAdjustment),
                  leading: Icon(
                    isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: isSelected ? primary : Colors.grey,
                  ),
                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
                ),
              );
            }),
            if (showAdjustment) ...[
              const SizedBox(height: 4),
              Text(
                profile.goal == 'Menurunkan berat badan'
                    ? 'Pilih Defisit Kalori Harian:'
                    : 'Pilih Surplus Kalori Harian:',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [300.0, 400.0, 500.0].map((kcal) {
                  final prefix = profile.goal == 'Menurunkan berat badan' ? '-' : '+';
                  return ChoiceChip(
                    label: Text('$prefix${kcal.toStringAsFixed(0)} kkal'),
                    selected: profile.calorieAdjustment == kcal,
                    onSelected: (_) => onGoalChanged(profile.goal, kcal),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Batas Baik Kalori Otomatis:',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  Text(
                    '${profile.targetCalories.toStringAsFixed(0)} kcal / hari',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}