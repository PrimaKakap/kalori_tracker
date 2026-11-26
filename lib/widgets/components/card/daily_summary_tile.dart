//lib/widgets/components/card/daily_summary_tile.dart
import 'package:flutter/material.dart';
import '../../../models/daily_summary.dart';

class DailySummaryTile extends StatelessWidget {
  final DateTime date;
  final DailySummary? summary;
  final double targetCalories;
  final bool isToday;

  const DailySummaryTile({
    super.key,
    required this.date,
    required this.summary,
    required this.targetCalories,
    this.isToday = false,
  });

  static const Color _todayTeal = Color(0xFF006A60);

  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dayNumber = date.day.toString().padLeft(2, '0');
    final dayName = _dayNames[date.weekday - 1];
    final hasData = summary != null && summary!.itemCount > 0;

    final bool isOver = hasData && summary!.totalCalories > targetCalories;
    final Color calColor = isOver
        ? Colors.red.shade600
        : (isDark ? const Color(0xFF80CBC4) : _todayTeal);

    // Warna solid hasil blending agar bayangan Card tidak tembus di Light Mode
    final Color? cardColor = isToday
        ? Color.alphaBlend(
            _todayTeal.withValues(alpha: isDark ? 0.24 : 0.09),
            theme.colorScheme.surface,
          )
        : null;

    final Color borderColor = isToday
        ? (isDark ? const Color(0xFF4DB6AC) : _todayTeal)
        : Colors.transparent;

    final Color todayTextColor = isDark ? const Color(0xFF80CBC4) : _todayTeal;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isToday ? 2 : (hasData ? 1.5 : 0.5),
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: borderColor,
          width: isToday ? 1.5 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Kotak Tanggal
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday
                    ? _todayTeal
                    : hasData
                        ? calColor.withValues(alpha: 0.14)
                        : Colors.grey.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                dayNumber,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isToday
                      ? Colors.white
                      : hasData
                          ? calColor
                          : Colors.grey.shade600,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Detail Tanggal & Ringkasan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$dayName, ${date.day}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isToday ? todayTextColor : null,
                        ),
                      ),
                      if (isToday) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: _todayTeal,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Hari Ini',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  if (!hasData)
                    Text(
                      'Data tidak tercatat',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: isToday
                            ? todayTextColor.withValues(alpha: 0.85)
                            : Colors.grey.shade500,
                      ),
                    )
                  else
                    Text(
                      '${summary!.itemCount} item • '
                      'P: ${summary!.totalProtein.toStringAsFixed(0)}g | '
                      'K: ${summary!.totalCarbs.toStringAsFixed(0)}g | '
                      'L: ${summary!.totalFat.toStringAsFixed(0)}g',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                      ),
                    ),
                ],
              ),
            ),

            // Total Kalori Harian
            if (hasData)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${summary!.totalCalories.toStringAsFixed(0)} kcal',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: calColor,
                    ),
                  ),
                  Text(
                    isOver ? 'Melebihi batas' : 'Aman',
                    style: TextStyle(fontSize: 11, color: calColor),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}