enum GoalType {
  loseWeight('Lose Weight', '📉', 1800, 100, 180),
  maintain('Stay Balanced', '⚖️', 2000, 90, 250),
  buildMuscle('Build Muscle', '💪', 2400, 140, 300);

  const GoalType(this.label, this.emoji, this.calorieTarget,
      this.proteinTarget, this.carbTarget);
  final String label;
  final String emoji;
  final int calorieTarget;
  final int proteinTarget;
  final int carbTarget;
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.address = '',
    this.goal = GoalType.maintain,
    this.preferences = const <String>{},
    this.orderUpdates = true,
    this.offers = false,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final GoalType goal;
  final Set<String> preferences;
  final bool orderUpdates;
  final bool offers;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    GoalType? goal,
    Set<String>? preferences,
    bool? orderUpdates,
    bool? offers,
  }) =>
      UserProfile(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        goal: goal ?? this.goal,
        preferences: preferences ?? this.preferences,
        orderUpdates: orderUpdates ?? this.orderUpdates,
        offers: offers ?? this.offers,
      );
}

/// Other customers shown in the admin Users page (mock).
class ManagedUser {
  ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.joined,
    this.active = true,
  });

  final String id;
  final String name;
  final String email;
  final DateTime joined;
  bool active;
}
