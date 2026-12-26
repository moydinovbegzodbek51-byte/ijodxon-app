/// Oxirgi o'qilgan bob va sahifa (scroll) pozitsiyasi modeli.
class ReadingProgress {
  const ReadingProgress({
    required this.userId,
    required this.workId,
    required this.chapterId,
    required this.scrollPosition,
    required this.updatedAt,
  });

  final String userId;
  final String workId;
  final String chapterId;
  final double scrollPosition;
  final DateTime updatedAt;

  ReadingProgress copyWith({
    String? userId,
    String? workId,
    String? chapterId,
    double? scrollPosition,
    DateTime? updatedAt,
  }) {
    return ReadingProgress(
      userId: userId ?? this.userId,
      workId: workId ?? this.workId,
      chapterId: chapterId ?? this.chapterId,
      scrollPosition: scrollPosition ?? this.scrollPosition,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    return ReadingProgress(
      userId: (json['user_id'] as String?) ?? 'guest',
      workId: json['work_id'] as String,
      chapterId: json['chapter_id'] as String,
      scrollPosition: (json['scroll_position'] as num?)?.toDouble() ?? 0,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'work_id': workId,
      'chapter_id': chapterId,
      'scroll_position': scrollPosition,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
