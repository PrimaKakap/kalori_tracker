//lib/widgets/components/card/empty_log_card.dart
import 'package:flutter/material.dart';

class EmptyLogCard extends StatelessWidget {
  const EmptyLogCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Icon(Icons.restaurant_menu, size: 36, color: Colors.grey),
          SizedBox(height: 8),
          Text(
            'Belum ada makanan atau minuman yang dicatat.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}