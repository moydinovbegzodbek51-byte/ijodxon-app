/// Foydalanuvchi va muallif profili modeli.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.fullName,
    this.bio = '',
    this.avatarUrl,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String fullName;
  final String bio;
  final String? avatarUrl;
  final DateTime createdAt;

  String get displayName =>
      fullName.trim().isNotEmpty ? fullName.trim() : username;

  UserProfile copyWith({
    String? id,
    String? username,
    String? fullName,
    String? bio,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      username: (json['username'] as String?) ?? 'ijodkor',
      fullName: (json['full_name'] as String?) ?? '',
      bio: (json['bio'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'bio': bio,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
