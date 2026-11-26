//lib/pages/food_picker_page.dart
import 'package:flutter/material.dart';
import '../databse/db_helper.dart';
import '../models/food_item.dart';
import '../models/meal_log.dart';
import '../widgets/components/buttons/add_custom_food_button.dart';
import '../widgets/components/card/food_form_dialog.dart';
import '../widgets/components/card/food_item_card.dart';
import '../widgets/components/card/log_food_dialog.dart';
import '../widgets/components/header/food_filter_header.dart';
import '../widgets/components/loading/bouncing_dots_loader.dart';

class FoodPickerPage extends StatefulWidget {
  final String selectedDate;

  const FoodPickerPage({super.key, required this.selectedDate});

  @override
  State<FoodPickerPage> createState() => _FoodPickerPageState();
}

class _FoodPickerPageState extends State<FoodPickerPage> {
  final TextEditingController _searchController = TextEditingController();
  List<FoodItem> _foods = [];
  bool _isInitialLoading = true;
  bool _isProcessing = false;
  String _selectedCategoryFilter = 'Semua';

  static const List<String> _foodCategories = [
    'Makanan Berat',
    'Makanan Ringan',
    'Minuman',
  ];

  static const List<String> _mealTimes = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Minuman / Camilan',
  ];

  @override
  void initState() {
    super.initState();
    _loadFoods(isInitial: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFoods({bool isInitial = false}) async {
    final futures = <Future<dynamic>>[
      DbHelper.instance.getFoods(
        keyword: _searchController.text.trim(),
        category: _selectedCategoryFilter,
      ),
      if (isInitial) Future.delayed(const Duration(milliseconds: 300)),
    ];

    final results = await Future.wait(futures);
    if (!mounted) return;
    setState(() {
      _foods = results[0] as List<FoodItem>;
      if (isInitial) _isInitialLoading = false;
    });
  }

  String _defaultMealTime(String category) {
    return category == 'Makanan Berat' ? 'Makan Siang' : 'Minuman / Camilan';
  }

  Future<void> _logFoodToToday({
    required FoodItem food,
    required String mealType,
    required double portionCount,
  }) async {
    setState(() => _isProcessing = true);

    final log = MealLog(
      foodName: food.name,
      mealType: mealType,
      gram: portionCount * 100.0,
      calories: food.caloriesPer100g * portionCount,
      protein: food.proteinPer100g * portionCount,
      carbs: food.carbsPer100g * portionCount,
      fat: food.fatPer100g * portionCount,
      date: widget.selectedDate,
    );

    await Future.wait([
      DbHelper.instance.insertMealLog(log),
      Future.delayed(const Duration(milliseconds: 280)),
    ]);

    if (!mounted) return;
    setState(() => _isProcessing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${food.name} (${log.calories.toStringAsFixed(0)} kcal) ditambahkan!'),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context, true);
  }

  void _openFoodForm({FoodItem? existingFood}) {
    final fallbackCat =
        _selectedCategoryFilter != 'Semua' ? _selectedCategoryFilter : 'Makanan Berat';

    FoodFormDialog.show(
      context,
      existingFood: existingFood,
      defaultCategory: fallbackCat,
      foodCategories: _foodCategories,
      mealTimes: _mealTimes,
      defaultMealTimeResolver: _defaultMealTime,
      onSave: (food, logImmediately, mealTime) async {
        if (existingFood != null) {
          setState(() => _isProcessing = true);
          await Future.wait([
            DbHelper.instance.updateFood(food),
            Future.delayed(const Duration(milliseconds: 250)),
          ]);
          await _loadFoods();
          if (!mounted) return;
          setState(() => _isProcessing = false);
        } else {
          setState(() => _isProcessing = true);
          await DbHelper.instance.insertFood(food);
          if (!mounted) return;
          if (logImmediately) {
            await _logFoodToToday(food: food, mealType: mealTime, portionCount: 1);
          } else {
            await Future.delayed(const Duration(milliseconds: 250));
            await _loadFoods();
            if (!mounted) return;
            setState(() => _isProcessing = false);
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih / Tambah Konsumsi')),
      body: SafeArea(
        child: LoadingOverlay(
          isLoading: _isProcessing,
          label: 'Memproses...',
          child: Column(
            children: [
              FoodFilterHeader(
                searchController: _searchController,
                categories: const ['Semua', ..._foodCategories],
                selectedCategory: _selectedCategoryFilter,
                onSearchChanged: () => _loadFoods(),
                onClearSearch: () {
                  _searchController.clear();
                  _loadFoods();
                },
                onCategorySelected: (cat) {
                  setState(() => _selectedCategoryFilter = cat);
                  _loadFoods();
                },
              ),
              const SizedBox(height: 8),
              AddCustomFoodButton(onPressed: () => _openFoodForm()),
              const SizedBox(height: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _isInitialLoading
                      ? const Center(
                          key: ValueKey('picker_loader'),
                          child: BouncingDotsLoader(label: 'Memuat daftar...'),
                        )
                      : _foods.isEmpty
                          ? const Center(
                              key: ValueKey('picker_empty'),
                              child: Text('Belum ada data pada kategori ini.'),
                            )
                          : ListView.separated(
                              key: ValueKey('picker_list_$_selectedCategoryFilter'),
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                              itemCount: _foods.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final food = _foods[index];
                                return FoodItemCard(
                                  food: food,
                                  onTap: () => LogFoodDialog.show(
                                    context,
                                    food: food,
                                    mealTimes: _mealTimes,
                                    initialMealTime: _defaultMealTime(food.category),
                                    onConfirm: (mealTime, multiplier) => _logFoodToToday(
                                      food: food,
                                      mealType: mealTime,
                                      portionCount: multiplier,
                                    ),
                                  ),
                                  onQuickAdd: () => _logFoodToToday(
                                    food: food,
                                    mealType: _defaultMealTime(food.category),
                                    portionCount: 1,
                                  ),
                                  onEdit: () => _openFoodForm(existingFood: food),
                                  onDelete: () async {
                                    if (food.id == null) return;
                                    setState(() => _isProcessing = true);
                                    await Future.wait([
                                      DbHelper.instance.deleteFood(food.id!),
                                      Future.delayed(const Duration(milliseconds: 250)),
                                    ]);
                                    await _loadFoods();
                                    if (!mounted) return;
                                    setState(() => _isProcessing = false);
                                  },
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}