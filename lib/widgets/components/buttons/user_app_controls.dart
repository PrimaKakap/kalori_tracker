//lib/widgets/components/buttons/user_app_controls.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UserAppControls extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  const UserAppControls({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Aplikasi'),
        content: const Text('Yakin ingin menutup aplikasi Calorie Tracker?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => SystemNavigator.pop(),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          SwitchListTile(
            secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Mode Gelap (Dark Mode)', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Sesuaikan tema tampilan aplikasi', style: TextStyle(fontSize: 12)),
            value: isDarkMode,
            onChanged: onDarkModeChanged,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text(
              'Keluar Aplikasi',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
            onTap: () => _confirmExit(context),
          ),
        ],
      ),
    );
  }
}