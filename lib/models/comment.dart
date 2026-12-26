import 'profile.dart';

/// Asar ostidagi foydalanuvchi izohi modeli.
class WorkComment {
  const WorkComment({
    required this.id,
    required this.workId,
    required this.userId,
    required this.body,
    required this.createdAt,
    this.author,
  });

  final String id;
  final String workId;
  final String userId;
  final String body;
  final DateTime createdAt;
  final UserProfile? author;

  String get authorName => author?.displayName ?? 'Kitobxon';

  factory WorkComment.fromJson(Map<String, dynamic> json) {
    final profileMap = json['profiles'] ?? json['author'];
    return WorkComment(
      id: json['id'] as String,
      workId: (json['work_id'] as String?) ?? '',
      userId: (json['user_id'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      author: profileMap is Map<String, dynamic>
          ? UserProfile.fromJson(profileMap)
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includeAuthor = false}) {
    final map = <String, dynamic>{
      'id': id,
      'work_id': workId,
      'user_id': userId,
      'body': body,
      'created_at': createdAt.toIso8601String(),
    };
    if (includeAuthor && author != null) {
      map['author'] = author!.toJson();
    }
    return map;
  }
}
