import 'package:netflix_app/model/plan.dart';

/// One viewer inside an account. Each has its own Watch Later list and progress.
class Profile {
  final String id;
  final String name;
  final int colorIndex;

  const Profile({
    required this.id,
    required this.name,
    required this.colorIndex,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json["id"] as String,
        name: json["name"] as String,
        colorIndex: (json["color"] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() =>
      {"id": id, "name": name, "color": colorIndex};
}

class Account {
  final String id;
  final String email;

  /// Null until the person picks a plan, or after they cancel it.
  final Plan? plan;
  final List<Profile> profiles;

  const Account({
    required this.id,
    required this.email,
    this.plan,
    this.profiles = const [],
  });

  factory Account.fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String email,
  }) =>
      Account(
        id: id,
        email: email,
        plan: Plan.fromName(json["plan"]),
        profiles: ((json["profiles"] as List<dynamic>?) ?? const [])
            .map((p) => Profile.fromJson(Map<String, dynamic>.from(p as Map)))
            .toList(),
      );

  /// The part that is saved. The id and email belong to the login itself.
  Map<String, dynamic> toJson() => {
        "plan": plan?.name,
        "profiles": profiles.map((p) => p.toJson()).toList(),
      };

  Account withPlan(Plan? plan) =>
      Account(id: id, email: email, plan: plan, profiles: profiles);

  Account withProfiles(List<Profile> profiles) =>
      Account(id: id, email: email, plan: plan, profiles: profiles);
}
