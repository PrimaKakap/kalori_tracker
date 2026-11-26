//lib/widgets/components/card/user_biodata_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/user_profile.dart';

class UserBiodataCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onEditBiodata;
  final VoidCallback onOpenTdeeQuiz;

  const UserBiodataCard({
    super.key,
    required this.profile,
    required this.onEditBiodata,
    required this.onOpenTdeeQuiz,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: primary.withValues(alpha: 0.15),
                  child: Icon(Icons.person, color: primary, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${profile.isMale ? "Laki-laki" : "Perempuan"} • ${profile.age} tahun '
                        '(${DateFormat('dd MMM yyyy').format(profile.birthDate)})',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Biodata',
                  icon: Icon(Icons.edit_outlined, color: primary),
                  onPressed: onEditBiodata,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MetricBox(label: 'Tinggi', value: '${profile.heightCm.toStringAsFixed(0)} cm'),
                _MetricBox(label: 'Berat', value: '${profile.weightKg.toStringAsFixed(1)} kg'),
                _MetricBox(label: 'BMR', value: '${profile.bmr.toStringAsFixed(0)} kcal'),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            // Kartu TDEE interaktif yang membuka halaman pertanyaan aktivitas
            InkWell(
              onTap: onOpenTdeeQuiz,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.bolt, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TDEE: ${profile.tdee.toStringAsFixed(0)} kcal / hari',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'Aktivitas: ${profile.activityLevel} (Tap untuk tes aktivitas)',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;

  const _MetricBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}