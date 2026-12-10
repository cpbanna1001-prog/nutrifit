import 'package:cloud_firestore/cloud_firestore.dart';

enum FitnessGoal {
  loseWeight('Lose Weight', 1600),
  maintain('Maintain Weight', 2000),
  buildMuscle('Build Muscle', 2500);

  const FitnessGoal(this.label, this.suggestedCalories);
  final String label;
  final int suggestedCalories;

  static FitnessGoal fromString(String value) => FitnessGoal.values
      .firstWhere((e) => e.name == value, orElse: () => FitnessGoal.maintain);
}

/// User + profile in one model (simple for a university project).
/// Profile fields are mutable so the Profile page can save changes.
class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.password = '',
    this.isAdmin = false,
    DateTime? joinedAt,
    this.phone = '',
    this.address = '',
    this.goal = FitnessGoal.maintain,
    this.dailyCalorieGoal = 2000,
    Set<String>? preferences,
    this.orderUpdates = true,
    this.newsletter = false,
  })  : joinedAt = joinedAt ?? DateTime.now(),
        preferences = preferences ?? <String>{};

  /// Firestore doc id == Firebase Auth uid.
  final String id;
  String name;
  final String email;
  String password;
  final bool isAdmin;
  final DateTime joinedAt;
  String phone;
  String address;
  FitnessGoal goal;
  int dailyCalorieGoal;
  Set<String> preferences;
  bool orderUpdates;
  bool newsletter;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'there' : parts.first;
  }

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Field names match what signup/profile already wrote to Firestore
  /// (uid, name, email, createdAt, ...) so existing user documents keep
  /// working without needing to be re-created.
  Map<String, dynamic> toFirestore() {
    final map = <String, dynamic>{
      'uid': id,
      'name': name,
      'email': email,
      'isAdmin': isAdmin,
      'createdAt': Timestamp.fromDate(joinedAt),
      'phone': phone,
      'address': address,
      'goal': goal.name,
      'dailyCalorieGoal': dailyCalorieGoal,
      'preferences': preferences.toList(),
      'orderUpdates': orderUpdates,
      'newsletter': newsletter,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (password.isNotEmpty) {
      map['password'] = password;
    }
    return map;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  static bool _parseBool(dynamic value, {bool fallback = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return fallback;
  }

  static int _parseInt(dynamic value, {int fallback = 2000}) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  factory AppUser.fromFirestore(String id, Map<String, dynamic> data) => AppUser(
        id: id,
        name: data['name']?.toString() ?? '',
        email: data['email']?.toString() ?? '',
        password: data['password']?.toString() ?? '',
        isAdmin: _parseBool(data['isAdmin']),
        joinedAt: _parseDate(data['createdAt']),
        phone: data['phone']?.toString() ?? '',
        address: data['address']?.toString() ?? '',
        goal: FitnessGoal.fromString(data['goal']?.toString() ?? 'maintain'),
        dailyCalorieGoal: _parseInt(data['dailyCalorieGoal']),
        preferences: data['preferences'] is Iterable
            ? Set<String>.from(
                (data['preferences'] as Iterable).map((e) => e.toString()),
              )
            : <String>{},
        orderUpdates: _parseBool(data['orderUpdates'], fallback: true),
        newsletter: _parseBool(data['newsletter']),
      );
}
