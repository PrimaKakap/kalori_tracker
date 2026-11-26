//lib/models/daily_summary.dart
class DailySummary {
  final String date; // Format: yyyy-MM-dd
  final int itemCount;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;

  const DailySummary({
    required this.date,
    required this.itemCount,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
  });
}