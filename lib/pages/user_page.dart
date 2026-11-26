//lib/pages/user_page.dart
import 'package:flutter/material.dart';
import '../databse/db_helper.dart';
import '../main.dart';
import '../models/user_profile.dart';
import '../widgets/components/buttons/user_app_controls.dart';
import '../widgets/components/card/goal_selector_card.dart';
import '../widgets/components/card/user_biodata_card.dart';
import '../widgets/components/card/user_biodata_dialog.dart';
import '../widgets/components/loading/bouncing_dots_loader.dart';
import 'tdee_quiz_page.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  UserProfile _profile = UserProfile();
  bool _isDarkMode = false;
  bool _isInitialLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final results = await Future.wait([
      DbHelper.instance.getUserProfile(),
      DbHelper.instance.getDarkMode(),
    ]);
    if (!mounted) return;
    setState(() {
      _profile = results[0] as UserProfile;
      _isDarkMode = results[1] as bool;
      _isInitialLoading = false;
    });
  }

  Future<void> _updateProfile(UserProfile updated) async {
    setState(() {
      _profile = updated;
      _isSaving = true;
    });

    await Future.wait([
      DbHelper.instance.saveUserProfile(updated),
      Future.delayed(const Duration(milliseconds: 250)),
    ]);

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Batas kalori harian otomatis diperbarui ke ${updated.targetCalories.toStringAsFixed(0)} kcal!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openTdeeQuiz() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => TdeeQuizPage(
          bmr: _profile.bmr,
          currentActivityLevel: _profile.activityLevel,
        ),
      ),
    );

    if (result != null) {
      await _updateProfile(_profile.copyWith(activityLevel: result));
    }
  }

  Future<void> _toggleDarkMode(bool value) async {
    setState(() => _isDarkMode = value);
    themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
    await DbHelper.instance.setDarkMode(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Target Kalori'), centerTitle: false),
      body: LoadingOverlay(
        isLoading: _isSaving,
        label: 'Menyinkronkan...',
        child: _isInitialLoading
            ? const Center(child: BouncingDotsLoader(label: 'Memuat profil...'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  UserBiodataCard(
                    profile: _profile,
                    onEditBiodata: () => UserBiodataDialog.show(
                      context,
                      profile: _profile,
                      onSave: _updateProfile,
                    ),
                    onOpenTdeeQuiz: _openTdeeQuiz,
                  ),
                  const SizedBox(height: 16),
                  GoalSelectorCard(
                    profile: _profile,
                    onGoalChanged: (goal, adj) => _updateProfile(
                      _profile.copyWith(goal: goal, calorieAdjustment: adj),
                    ),
                  ),
                  const SizedBox(height: 16),
                  UserAppControls(
                    isDarkMode: _isDarkMode,
                    onDarkModeChanged: _toggleDarkMode,
                  ),
                ],
              ),
      ),
    );
  }
}