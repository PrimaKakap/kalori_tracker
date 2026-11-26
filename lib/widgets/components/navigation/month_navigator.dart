//lib/widgets/components/navigation/month_navigator.dart
import 'package:flutter/material.dart';

class MonthNavigator extends StatelessWidget {
  final int selectedYear;
  final int selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final void Function(int year, int month) onMonthPicked;

  const MonthNavigator({
    super.key,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onMonthPicked,
  });

  static const List<String> monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  bool get _canGoNext {
    final now = DateTime.now();
    return selectedYear < now.year ||
        (selectedYear == now.year && selectedMonth < now.month);
  }

  Future<void> _showMonthYearPicker(BuildContext context) async {
    final now = DateTime.now();
    int tempYear = selectedYear;
    int tempMonth = selectedMonth;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final primary = Theme.of(context).colorScheme.primary;
          final canNextYear = tempYear < now.year;

          return AlertDialog(
            title: const Text('Pilih Bulan & Tahun'),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setDialogState(() => tempYear--),
                      ),
                      Text(
                        '$tempYear',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: canNextYear
                            ? () {
                                setDialogState(() {
                                  tempYear++;
                                  if (tempYear == now.year && tempMonth > now.month) {
                                    tempMonth = now.month;
                                  }
                                });
                              }
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (_, index) {
                      final m = index + 1;
                      final isFuture = tempYear > now.year ||
                          (tempYear == now.year && m > now.month);
                      final isSelected = m == tempMonth && !isFuture;

                      return InkWell(
                        onTap: isFuture
                            ? null
                            : () => setDialogState(() => tempMonth = m),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isFuture
                                ? Colors.grey.withValues(alpha: 0.06)
                                : isSelected
                                    ? primary
                                    : primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            monthNames[index].substring(0, 3),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isFuture
                                  ? Colors.grey.shade400
                                  : isSelected
                                      ? Colors.white
                                      : null,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onMonthPicked(tempYear, tempMonth);
                },
                child: const Text('Terapkan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = '${monthNames[selectedMonth - 1]} $selectedYear';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: onPreviousMonth,
        ),
        TextButton.icon(
          onPressed: () => _showMonthYearPicker(context),
          icon: const Icon(Icons.calendar_month, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _canGoNext ? onNextMonth : null,
        ),
      ],
    );
  }
}