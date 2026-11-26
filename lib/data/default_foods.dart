//lib/data/default_foods.dart
import '../models/food_item.dart';

final List<FoodItem> defaultFoods = [
  // Makanan Berat
  FoodItem(
    name: 'Nasi Putih',
    category: 'Makanan Berat',
    caloriesPer100g: 130,
    proteinPer100g: 2.7,
    carbsPer100g: 28.0,
    fatPer100g: 0.3,
  ),
  FoodItem(
    name: 'Dada Ayam Panggang/Rebus',
    category: 'Makanan Berat',
    caloriesPer100g: 165,
    proteinPer100g: 31.0,
    carbsPer100g: 0.0,
    fatPer100g: 3.6,
  ),
  FoodItem(
    name: 'Telur Ayam Rebus',
    category: 'Makanan Berat',
    caloriesPer100g: 155,
    proteinPer100g: 13.0,
    carbsPer100g: 1.1,
    fatPer100g: 11.0,
  ),
  FoodItem(
    name: 'Tempe Goreng',
    category: 'Makanan Berat',
    caloriesPer100g: 225,
    proteinPer100g: 18.0,
    carbsPer100g: 9.0,
    fatPer100g: 14.0,
  ),
  FoodItem(
    name: 'Tahu Putih',
    category: 'Makanan Berat',
    caloriesPer100g: 76,
    proteinPer100g: 8.0,
    carbsPer100g: 1.9,
    fatPer100g: 4.8,
  ),
  FoodItem(
    name: 'Oatmeal Kering',
    category: 'Makanan Berat',
    caloriesPer100g: 389,
    proteinPer100g: 16.9,
    carbsPer100g: 66.3,
    fatPer100g: 6.9,
  ),

  // Makanan Ringan
  FoodItem(
    name: 'Pisang',
    category: 'Makanan Ringan',
    caloriesPer100g: 89,
    proteinPer100g: 1.1,
    carbsPer100g: 22.8,
    fatPer100g: 0.3,
  ),

  // Minuman
  FoodItem(
    name: 'Susu Full Cream',
    category: 'Minuman',
    caloriesPer100g: 61,
    proteinPer100g: 3.2,
    carbsPer100g: 4.8,
    fatPer100g: 3.3,
  ),
  FoodItem(
    name: 'Kopi Hitam Tanpa Gula',
    category: 'Minuman',
    caloriesPer100g: 2,
    proteinPer100g: 0.1,
    carbsPer100g: 0.0,
    fatPer100g: 0.0,
  ),
];