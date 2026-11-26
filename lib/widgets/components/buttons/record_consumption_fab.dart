//lib/widgets/components/buttons/record_consumption_fab.dart
import 'package:flutter/material.dart';

class RecordConsumptionFab extends StatelessWidget {
  final VoidCallback onPressed;

  const RecordConsumptionFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: const Text('Catat Konsumsi'),
    );
  }
}