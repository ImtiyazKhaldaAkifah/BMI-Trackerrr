import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  /// 'L' atau 'P' (lihat core/constants/gender.dart)
  @HiveField(1)
  String gender;

  @HiveField(2)
  int age;

  /// Tinggi badan dalam sentimeter.
  @HiveField(3)
  double heightCm;

  /// Berat awal saat onboarding, dalam kilogram.
  @HiveField(4)
  double initialWeightKg;

  @HiveField(5)
  DateTime createdAt;

  UserProfile({
    required this.name,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.initialWeightKg,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Tinggi dalam meter (dipakai di rumus IMT).
  double get heightM => heightCm / 100;

  UserProfile copyWith({
    String? name,
    String? gender,
    int? age,
    double? heightCm,
    double? initialWeightKg,
    DateTime? createdAt,
  }) {
    return UserProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      initialWeightKg: initialWeightKg ?? this.initialWeightKg,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
