class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.role,
    required this.avatarUrl,
    this.notificationsEnabled = true,
  });

  final String name;
  final String email;
  final String role;
  final String avatarUrl;
  final bool notificationsEnabled;

  UserProfile copyWith({
    String? name,
    String? email,
    String? role,
    String? avatarUrl,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
