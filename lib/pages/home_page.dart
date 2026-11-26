//lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../databse/db_helper.dart';
import '../models/meal_log.dart';
import '../widgets/calorie_summary_card.dart';
import '../widgets/components/buttons/record_consumption_fab.dart';
import '../widgets/components/card/edit_meal_log_dialog.dart';
import '../widgets/components/card/empty_log_card.dart';
import '../widgets/components/card/meal_log_card.dart';
import '../widgets/components/card/target_calorie_dialog.dart';
import '../widgets/components/loading/bouncing_dots_loader.dart';
import '../widgets/components/navigation/date_navigator.dart';
import 'food_picker_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();
  double _targetCalories = 2000.0;
  List<MealLog> _logs = [];
  bool _isInitialLoading = true;
  bool _isProcessing = false;

  String get _formattedDateKey => DateFormat('yyyy-MM-dd').format(_selectedDate);

  String get _displayDateLabel {
    final now = DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    final yesterdayKey = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));

    if (_formattedDateKey == todayKey) return 'Hari Ini';
    if (_formattedDateKey == yesterdayKey) return 'Kemarin';
    return DateFormat('dd MMM yyyy').format(_selectedDate);
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final results = await Future.wait([
      DbHelper.instance.getDailyCalorieTarget(),
      DbHelper.instance.getMealLogsByDate(_formattedDateKey),
      Future.delayed(const Duration(milliseconds: 350)),
    ]);

    if (!mounted) return;
    setState(() {
      _targetCalories = results[0] as double;
      _logs = results[1] as List<MealLog>;
      _isInitialLoading = false;
    });
  }

  Future<void> reloadSilent() async {
    final target = await DbHelper.instance.getDailyCalorieTarget();
    final logs = await DbHelper.instance.getMealLogsByDate(_formattedDateKey);
    if (!mounted) return;
    setState(() {
      _targetCalories = target;
      _logs = logs;
    });
  }

  Future<void> _runCrudWithLoader(Future<void> Function() action) async {
    setState(() => _isProcessing = true);
    await Future.wait([
      action(),
      Future.delayed(const Duration(milliseconds: 280)),
    ]);

    final target = await DbHelper.instance.getDailyCalorieTarget();
    final logs = await DbHelper.instance.getMealLogsByDate(_formattedDateKey);

    if (!mounted) return;
    setState(() {
      _targetCalories = target;
      _logs = logs;
      _isProcessing = false;
    });
  }

  Future<void> _changeDate(DateTime newDate) async {
    setState(() => _selectedDate = newDate);
    final logs = await DbHelper.instance.getMealLogsByDate(_formattedDateKey);
    if (!mounted) return;
    setState(() => _logs = logs);
  }

  Route<bool> _smoothPageRoute(Widget page) {
    return PageRouteBuilder<bool>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double totalCalories = _logs.fold(0, (sum, item) => sum + item.calories);
    final double totalProtein = _logs.fold(0, (sum, item) => sum + item.protein);
    final double totalCarbs = _logs.fold(0, (sum, item) => sum + item.carbs);
    final double totalFat = _logs.fold(0, (sum, item) => sum + item.fat);

    return Scaffold(
      appBar: AppBar(title: const Text('Calorie Tracker'), centerTitle: false),
      body: LoadingOverlay(
        isLoading: _isProcessing,
        label: 'Menyimpan...',
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _isInitialLoading
              ? const Center(
                  key: ValueKey('home_loader'),
                  child: BouncingDotsLoader(label: 'Memuat data harian...'),
                )
              : RefreshIndicator(
                  key: const ValueKey('home_content'),
                  onRefresh: () => _runCrudWithLoader(() async {}),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    children: [
                      DateNavigator(
                        displayLabel: _displayDateLabel,
                        selectedDate: _selectedDate,
                        onPreviousDay: () =>
                            _changeDate(_selectedDate.subtract(const Duration(days: 1))),
                        onNextDay: () => _changeDate(_selectedDate.add(const Duration(days: 1))),
                        onDatePicked: _changeDate,
                      ),
                      const SizedBox(height: 8),
                      CalorieSummaryCard(
                        targetCalories: _targetCalories,
                        consumedCalories: totalCalories,
                        totalProtein: totalProtein,
                        totalCarbs: totalCarbs,
                        totalFat: totalFat,
                        onEditTarget: () => TargetCalorieDialog.show(
                          context,
                          currentTarget: _targetCalories,
                          onSave: (newTarget) => _runCrudWithLoader(
                            () => DbHelper.instance.setDailyCalorieTarget(newTarget),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Konsumsi Tercatat',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (_logs.isEmpty)
                        const EmptyLogCard()
                      else
                        ..._logs.map(
                          (log) => MealLogCard(
                            log: log,
                            onTap: () => EditMealLogDialog.show(
                              context,
                              log: log,
                              onUpdate: (updatedLog) => _runCrudWithLoader(
                                () => DbHelper.instance.updateMealLog(updatedLog),
                              ),
                            ),
                            onDelete: () {
                              if (log.id == null) return;
                              _runCrudWithLoader(() => DbHelper.instance.deleteMealLog(log.id!));
                            },
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
      floatingActionButton: RecordConsumptionFab(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            _smoothPageRoute(FoodPickerPage(selectedDate: _formattedDateKey)),
          );
          if (added == true) {
            await _runCrudWithLoader(() async {});
          }
        },
      ),
    );
  }
}