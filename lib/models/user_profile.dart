//lib/models/user_profile.dart
class UserProfile {
  final String name;
  final bool isMale;
  final double heightCm;
  final double weightKg;
  final DateTime birthDate;
  final String activityLevel; // Ringan, Sedang, Sangat Aktif, Aktif Ekstrim
  final String goal; // Menjaga berat badan, Menurunkan berat badan, Menaikkan berat badan
  final double calorieAdjustment; // 300 - 500 kkal untuk defisit/surplus

  UserProfile({
    this.name = 'Pengguna',
    this.isMale = true,
    this.heightCm = 170,
    this.weightKg = 65,
    DateTime? birthDate,
    this.activityLevel = 'Sedang',
    this.goal = 'Menjaga berat badan',
    this.calorieAdjustment = 400,
  }) : birthDate = birthDate ?? DateTime(2004, 1, 1);

  int get age {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  /// Rumus BMR Mifflin-St Jeor
  double get bmr {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return isMale ? (base + 5) : (base - 161);
  }

  double get activityMultiplier {
    switch (activityLevel) {
      case 'Ringan':
        return 1.375;
      case 'Sedang':
        return 1.55;
      case 'Sangat Aktif':
        return 1.725;
      case 'Aktif Ekstrim':
        return 1.9;
      default:
        return 1.55;
    }
  }

  /// TDEE = BMR x Faktor Aktivitas
  double get tdee => bmr * activityMultiplier;

  /// Target Kalori Harian sesuai Goals
  double get targetCalories {
    switch (goal) {
      case 'Menurunkan berat badan':
        return (tdee - calorieAdjustment).clamp(1000, 10000);
      case 'Menaikkan berat badan':
        return tdee + calorieAdjustment;
      case 'Menjaga berat badan':
      default:
        return tdee;
    }
  }

  UserProfile copyWith({
    String? name,
    bool? isMale,
    double? heightCm,
    double? weightKg,
    DateTime? birthDate,
    String? activityLevel,
    String? goal,
    double? calorieAdjustment,
  }) {
    return UserProfile(
      name: name ?? this.name,
      isMale: isMale ?? this.isMale,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      birthDate: birthDate ?? this.birthDate,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      calorieAdjustment: calorieAdjustment ?? this.calorieAdjustment,
    );
  }
}