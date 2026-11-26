//lib/pages/monthly_log_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../databse/db_helper.dart';
import '../models/daily_summary.dart';
import '../widgets/components/card/daily_summary_tile.dart';
import '../widgets/components/card/monthly_overview_card.dart';
import '../widgets/components/loading/bouncing_dots_loader.dart';
import '../widgets/components/navigation/month_navigator.dart';

class MonthlyLogPage extends StatefulWidget {
  const MonthlyLogPage({super.key});

  @override
  State<MonthlyLogPage> createState() => MonthlyLogPageState();
}

class MonthlyLogPageState extends State<MonthlyLogPage> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  double _targetCalories = 2000.0;
  Map<String, DailySummary> _summaries = {};
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMonthData(isInitial: true);
  }

  Future<void> _loadMonthData({bool isInitial = false}) async {
    final results = await Future.wait([
      DbHelper.instance.getDailyCalorieTarget(),
      DbHelper.instance.getMonthlySummary(_selectedYear, _selectedMonth),
      if (isInitial) Future.delayed(const Duration(milliseconds: 300)),
    ]);

    if (!mounted) return;
    setState(() {
      _targetCalories = results[0] as double;
      _summaries = results[1] as Map<String, DailySummary>;
      if (isInitial) _isInitialLoading = false;
    });
  }

  Future<void> reloadSilent() async {
    await _loadMonthData(isInitial: false);
  }

  void _changeMonth(int year, int month) {
    final now = DateTime.now();
    // Cegah perpindahan ke bulan masa depan
    if (year > now.year || (year == now.year && month > now.month)) {
      return;
    }
    setState(() {
      _selectedYear = year;
      _selectedMonth = month;
    });
    _loadMonthData();
  }

  void _goPreviousMonth() {
    if (_selectedMonth == 1) {
      _changeMonth(_selectedYear - 1, 12);
    } else {
      _changeMonth(_selectedYear, _selectedMonth - 1);
    }
  }

  void _goNextMonth() {
    if (_selectedMonth == 12) {
      _changeMonth(_selectedYear + 1, 1);
    } else {
      _changeMonth(_selectedYear, _selectedMonth + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth = _selectedYear == now.year && _selectedMonth == now.month;
    final totalDaysInMonth = DateUtils.getDaysInMonth(_selectedYear, _selectedMonth);

    // Bulan ini: start dari tanggal hari ini turun ke tgl 1 (26 -> 1)
    // Bulan lalu: jika ada data, tampilkan dari tgl terakhir turun ke tgl 1 (30/31 -> 1)
    final List<int> visibleDays;
    if (isCurrentMonth) {
      visibleDays = List.generate(now.day, (i) => now.day - i);
    } else if (_summaries.isNotEmpty) {
      visibleDays = List.generate(totalDaysInMonth, (i) => totalDaysInMonth - i);
    } else {
      visibleDays = [];
    }

    final activeLogs = _summaries.values.toList();
    final totalMonthlyCalories = activeLogs.fold<double>(0, (sum, e) => sum + e.totalCalories);
    final averageCalories = activeLogs.isEmpty ? 0.0 : (totalMonthlyCalories / activeLogs.length);
    final elapsedDays = isCurrentMonth ? now.day : totalDaysInMonth;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Bulanan'), centerTitle: false),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _isInitialLoading
            ? const Center(
                key: ValueKey('monthly_loader'),
                child: BouncingDotsLoader(label: 'Memuat rekap bulanan...'),
              )
            : RefreshIndicator(
                key: ValueKey('monthly_list_${_selectedYear}_$_selectedMonth'),
                onRefresh: reloadSilent,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: visibleDays.isEmpty ? 3 : visibleDays.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return MonthNavigator(
                        selectedYear: _selectedYear,
                        selectedMonth: _selectedMonth,
                        onPreviousMonth: _goPreviousMonth,
                        onNextMonth: _goNextMonth,
                        onMonthPicked: _changeMonth,
                      );
                    }
                    if (index == 1) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 14),
                        child: MonthlyOverviewCard(
                          loggedDaysCount: activeLogs.length,
                          totalDaysInMonth: elapsedDays,
                          averageCalories: averageCalories,
                          targetCalories: _targetCalories,
                        ),
                      );
                    }

                    if (visibleDays.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.event_busy, size: 36, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'Data tidak tercatat pada bulan ini',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }

                    final day = visibleDays[index - 2];
                    final date = DateTime(_selectedYear, _selectedMonth, day);
                    final dateKey = DateFormat('yyyy-MM-dd').format(date);
                    final isToday = isCurrentMonth && day == now.day;

                    return DailySummaryTile(
                      date: date,
                      summary: _summaries[dateKey],
                      targetCalories: _targetCalories,
                      isToday: isToday,
                    );
                  },
                ),
              ),
      ),
    );
  }
}