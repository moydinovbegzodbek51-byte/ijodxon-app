/// Asar bobi yoki she'r modeli.
/// [audioUrl] maydoni kelajakda audio pleyer qo'shish uchun ajratilgan.
class Chapter {
  const Chapter({
    required this.id,
    required this.workId,
    required this.title,
    required this.content,
    required this.orderIndex,
    this.audioUrl,
    required this.createdAt,
  });

  final String id;
  final String workId;
  final String title;
  final String content;
  final int orderIndex;
  final String? audioUrl;
  final DateTime createdAt;

  bool get hasAudio => audioUrl != null && audioUrl!.trim().isNotEmpty;

  Chapter copyWith({
    String? id,
    String? workId,
    String? title,
    String? content,
    int? orderIndex,
    String? audioUrl,
    bool clearAudioUrl = false,
    DateTime? createdAt,
  }) {
    return Chapter(
      id: id ?? this.id,
      workId: workId ?? this.workId,
      title: title ?? this.title,
      content: content ?? this.content,
      orderIndex: orderIndex ?? this.orderIndex,
      audioUrl: clearAudioUrl ? null : (audioUrl ?? this.audioUrl),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as String,
      workId: (json['work_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      audioUrl: json['audio_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'work_id': workId,
      'title': title,
      'content': content,
      'order_index': orderIndex,
      'audio_url': audioUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
