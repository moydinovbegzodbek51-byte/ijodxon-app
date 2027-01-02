/// Foydalanuvchi va muallif profili modeli.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.fullName,
    this.bio = '',
    this.avatarUrl,
    this.isAdmin = false,
    this.isPremium = false,
    this.premiumUntil,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String fullName;
  final String bio;
  final String? avatarUrl;
  final bool isAdmin;
  final bool isPremium;
  final DateTime? premiumUntil;
  final DateTime createdAt;

  String get displayName =>
      fullName.trim().isNotEmpty ? fullName.trim() : username;

  bool get hasActivePremium =>
      isPremium &&
      (premiumUntil == null || premiumUntil!.isAfter(DateTime.now()));

  UserProfile copyWith({
    String? id,
    String? username,
    String? fullName,
    String? bio,
    String? avatarUrl,
    bool? isAdmin,
    bool? isPremium,
    DateTime? premiumUntil,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isAdmin: isAdmin ?? this.isAdmin,
      isPremium: isPremium ?? this.isPremium,
      premiumUntil: premiumUntil ?? this.premiumUntil,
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
      isAdmin: (json['is_admin'] as bool?) ?? false,
      isPremium: (json['is_premium'] as bool?) ?? false,
      premiumUntil: json['premium_until'] != null
          ? DateTime.tryParse(json['premium_until'].toString())
          : null,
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
      'is_admin': isAdmin,
      'is_premium': isPremium,
      'premium_until': premiumUntil?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
