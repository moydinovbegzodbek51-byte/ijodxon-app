import 'chapter.dart';
import 'profile.dart';

/// Asar (kitob, she'rlar to'plami, hikoya yoki roman) modeli.
class Work {
  const Work({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    this.coverUrl,
    required this.category,
    required this.contentType,
    this.tags = const [],
    required this.status,
    this.audioUrl,
    this.likesCount = 0,
    this.viewsCount = 0,
    required this.createdAt,
    this.author,
    this.chapters = const [],
  });

  final String id;
  final String authorId;
  final String title;
  final String description;
  final String? coverUrl;
  final String category;
  final String contentType; // 'Kitob' | "She'r" | 'Asar'
  final List<String> tags;
  final String status; // 'draft' | 'published'
  final String? audioUrl;
  final int likesCount;
  final int viewsCount;
  final DateTime createdAt;

  final UserProfile? author;
  final List<Chapter> chapters;

  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';
  bool get hasAudio => audioUrl != null && audioUrl!.trim().isNotEmpty;
  String get statusLabel => isPublished ? 'Nashr etilgan' : 'Qoralama';
  String get authorName => author?.displayName ?? "Noma'lum muallif";

  Work copyWith({
    String? id,
    String? authorId,
    String? title,
    String? description,
    String? coverUrl,
    bool clearCoverUrl = false,
    String? category,
    String? contentType,
    List<String>? tags,
    String? status,
    String? audioUrl,
    int? likesCount,
    int? viewsCount,
    DateTime? createdAt,
    UserProfile? author,
    List<Chapter>? chapters,
  }) {
    return Work(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      title: title ?? this.title,
      description: description ?? this.description,
      coverUrl: clearCoverUrl ? null : (coverUrl ?? this.coverUrl),
      category: category ?? this.category,
      contentType: contentType ?? this.contentType,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      audioUrl: audioUrl ?? this.audioUrl,
      likesCount: likesCount ?? this.likesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
      author: author ?? this.author,
      chapters: chapters ?? this.chapters,
    );
  }

  factory Work.fromJson(Map<String, dynamic> json) {
    final profileMap = json['profiles'];
    final chapterList = json['chapters'];

    final parsedTags = <String>[];
    if (json['tags'] is List) {
      for (final item in json['tags'] as List) {
        if (item != null && item.toString().trim().isNotEmpty) {
          parsedTags.add(item.toString());
        }
      }
    }

    final parsedChapters = <Chapter>[];
    if (chapterList is List) {
      for (final item in chapterList) {
        if (item is Map<String, dynamic>) {
          parsedChapters.add(Chapter.fromJson(item));
        }
      }
      parsedChapters.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    }

    return Work(
      id: json['id'] as String,
      authorId: (json['author_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      category: (json['category'] as String?) ?? 'Hikoyalar',
      contentType: (json['content_type'] as String?) ?? 'Asar',
      tags: parsedTags,
      status: (json['status'] as String?) ?? 'draft',
      audioUrl: json['audio_url'] as String?,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      viewsCount: (json['views_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      author: profileMap is Map<String, dynamic>
          ? UserProfile.fromJson(profileMap)
          : (json['author'] is Map<String, dynamic>
              ? UserProfile.fromJson(json['author'] as Map<String, dynamic>)
              : null),
      chapters: parsedChapters,
    );
  }

  Map<String, dynamic> toJson({bool includeRelations = false}) {
    final map = <String, dynamic>{
      'id': id,
      'author_id': authorId,
      'title': title,
      'description': description,
      'cover_url': coverUrl,
      'category': category,
      'content_type': contentType,
      'tags': tags,
      'status': status,
      'audio_url': audioUrl,
      'likes_count': likesCount,
      'views_count': viewsCount,
      'created_at': createdAt.toIso8601String(),
    };
    if (includeRelations) {
      map['author'] = author?.toJson();
      map['chapters'] = chapters.map((c) => c.toJson()).toList();
    }
    return map;
  }
}
