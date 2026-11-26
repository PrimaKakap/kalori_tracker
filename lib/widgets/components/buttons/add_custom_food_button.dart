//lib/widgets/components/buttons/add_custom_food_button.dart
import 'package:flutter/material.dart';

class AddCustomFoodButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddCustomFoodButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Simpan Makanan / Minuman Kemasan Baru'),
        ),
      ),
    );
  }
}