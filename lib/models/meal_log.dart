//lib/models/meal_log.dart
class MealLog {
  final int? id;
  final String foodName;
  final String mealType; // Sarapan, Makan Siang, Makan Malam, Camilan
  final double gram;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String date; // Format: yyyy-MM-dd

  MealLog({
    this.id,
    required this.foodName,
    required this.mealType,
    required this.gram,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'food_name': foodName,
      'meal_type': mealType,
      'gram': gram,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'date': date,
    };
  }

  factory MealLog.fromMap(Map<String, dynamic> map) {
    return MealLog(
      id: map['id'] as int?,
      foodName: map['food_name'] as String,
      mealType: map['meal_type'] as String,
      gram: (map['gram'] as num).toDouble(),
      calories: (map['calories'] as num).toDouble(),
      protein: (map['protein'] as num).toDouble(),
      carbs: (map['carbs'] as num).toDouble(),
      fat: (map['fat'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}