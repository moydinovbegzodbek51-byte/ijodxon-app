import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/config.dart';
import '../models/chapter.dart';
import '../models/comment.dart';
import '../models/profile.dart';
import '../models/reading_progress.dart';
import '../models/work.dart';
import 'local_store.dart';
import 'mock_data.dart';

/// Asar yaratish yoki tahrirlash uchun kiruvchi ma'lumot.
class WorkDraftInput {
  const WorkDraftInput({
    this.id,
    required this.title,
    required this.description,
    this.coverUrl,
    this.coverBytes,
    this.coverExtension = 'jpg',
    required this.category,
    required this.contentType,
    required this.tags,
    required this.status,
    required this.chapters,
  });

  final String? id;
  final String title;
  final String description;
  final String? coverUrl;
  final Uint8List? coverBytes;
  final String coverExtension;
  final String category;
  final String contentType;
  final List<String> tags;
  final String status; // 'draft' | 'published'
  final List<ChapterDraftInput> chapters;
}

class ChapterDraftInput {
  const ChapterDraftInput({
    this.id,
    required this.title,
    required this.content,
    this.audioUrl,
  });

  final String? id;
  final String title;
  final String content;
  final String? audioUrl;
}

/// Ilovaning yagona ma'lumotlar qatlami (Demo yoki Supabase).
abstract class AppRepository {
  bool get isDemoMode;

  Future<UserProfile?> getCurrentProfile();

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  });

  Future<void> signOut();

  Future<UserProfile> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
  });

  Future<UserProfile?> getAuthorProfile(String authorId);

  Future<List<Work>> fetchPublishedWorks();

  Future<List<Work>> fetchMyWorks(String userId);

  Future<Work> saveWork(WorkDraftInput input, UserProfile author);

  Future<void> deleteWork(String workId);

  Future<void> incrementViews(String workId);

  Future<Set<String>> fetchBookmarkIds(String userId);

  Future<bool> toggleBookmark(String userId, String workId);

  Future<Set<String>> fetchLikedWorkIds(String userId);

  Future<int> toggleLike(String userId, String workId);

  Future<List<WorkComment>> fetchComments(String workId);

  Future<WorkComment> addComment({
    required String workId,
    required UserProfile user,
    required String body,
  });

  Future<void> deleteComment(String commentId);

  Future<List<ReadingProgress>> fetchReadingProgress(String? userId);

  Future<void> saveReadingProgress(ReadingProgress progress, {bool isGuest});
}

/// Supabase kalitlari kiritilmaganda ishlaydigan to'liq funksional Demo repozitoriy.
class DemoAppRepository implements AppRepository {
  DemoAppRepository(this._store) {
    _works = _store.loadDemoWorks() ?? List<Work>.from(MockData.initialWorks);
    _comments =
        _store.loadDemoComments() ?? List<WorkComment>.from(MockData.initialComments);
    _currentUser = _store.loadDemoUser();
  }

  final LocalStore _store;
  final Uuid _uuid = const Uuid();
  late List<Work> _works;
  late List<WorkComment> _comments;
  UserProfile? _currentUser;

  @override
  bool get isDemoMode => true;

  @override
  Future<UserProfile?> getCurrentProfile() async => _currentUser;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw Exception("Iltimos, to'g'ri elektron pochta kiriting.");
    }
    if (password.trim().length < 6) {
      throw Exception("Parol kamida 6 ta belgidan iborat bo'lishi kerak.");
    }

    final existing = _store.loadDemoUser();
    final namePart = normalized.split('@').first;
    final cleanUsername =
        namePart.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');

    final user = existing ??
        UserProfile(
          id: 'demo-user-$cleanUsername',
          username: cleanUsername.isEmpty ? 'kitobxon' : cleanUsername,
          fullName: _capitalize(namePart.replaceAll(RegExp(r'[._-]'), ' ')),
          bio: "Ijodxon platformasida kitobxon va havaskor ijodkor.",
          createdAt: DateTime.now(),
        );
    _currentUser = user;
    await _store.saveDemoUser(user);
    return user;
  }

  @override
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  }) async {
    if (!email.contains('@')) {
      throw Exception("Iltimos, to'g'ri elektron pochta kiriting.");
    }
    if (password.trim().length < 6) {
      throw Exception("Parol kamida 6 ta belgidan iborat bo'lishi kerak.");
    }
    final cleanUsername = username.trim().toLowerCase().replaceAll(' ', '_');
    final user = UserProfile(
      id: 'demo-${_uuid.v4().substring(0, 8)}',
      username: cleanUsername.isEmpty ? 'ijodkor' : cleanUsername,
      fullName: fullName.trim().isEmpty ? cleanUsername : fullName.trim(),
      bio: "Yangi kitobxon va ijodkor.",
      createdAt: DateTime.now(),
    );
    _currentUser = user;
    await _store.saveDemoUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    await _store.saveDemoUser(null);
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
  }) async {
    final current = _currentUser;
    if (current == null) throw Exception("Avval tizimga kiring.");
    final updated = current.copyWith(
      fullName: fullName.trim(),
      username: username.trim().toLowerCase().replaceAll(' ', '_'),
      bio: bio.trim(),
    );
    _currentUser = updated;
    await _store.saveDemoUser(updated);

    // Muallif ma'lumotlarini uning asarlarida ham yangilash.
    _works = _works.map((w) {
      if (w.authorId == updated.id) {
        return w.copyWith(author: updated);
      }
      return w;
    }).toList();
    await _store.saveDemoWorks(_works);
    return updated;
  }

  @override
  Future<UserProfile?> getAuthorProfile(String authorId) async {
    if (_currentUser?.id == authorId) return _currentUser;
    for (final author in MockData.authors) {
      if (author.id == authorId) return author;
    }
    for (final work in _works) {
      if (work.authorId == authorId && work.author != null) {
        return work.author;
      }
    }
    return null;
  }

  @override
  Future<List<Work>> fetchPublishedWorks() async {
    return _works.where((w) => w.isPublished).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<Work>> fetchMyWorks(String userId) async {
    return _works.where((w) => w.authorId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Work> saveWork(WorkDraftInput input, UserProfile author) async {
    final workId = input.id ?? 'work-${_uuid.v4()}';
    final now = DateTime.now();

    final chapters = <Chapter>[];
    for (var i = 0; i < input.chapters.length; i++) {
      final ch = input.chapters[i];
      chapters.add(
        Chapter(
          id: ch.id ?? 'ch-${_uuid.v4()}',
          workId: workId,
          title: ch.title.trim().isEmpty ? '${i + 1}-bob' : ch.title.trim(),
          content: ch.content,
          orderIndex: i,
          audioUrl: ch.audioUrl,
          createdAt: now,
        ),
      );
    }

    final totalWords = chapters.fold<int>(
      0,
      (sum, c) =>
          sum +
          c.content
              .trim()
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .length,
    );
    final readingMinutes = (totalWords / 180).ceil().clamp(1, 999);

    final existingIdx = _works.indexWhere((w) => w.id == workId);
    final work = existingIdx >= 0
        ? _works[existingIdx].copyWith(
            title: input.title.trim(),
            description: input.description.trim(),
            coverUrl: input.coverUrl ?? _works[existingIdx].coverUrl ?? 'gradient:0',
            category: input.category,
            contentType: input.contentType,
            tags: input.tags,
            status: input.status,
            readingTimeMinutes: readingMinutes,
            chapters: chapters,
            author: author,
          )
        : Work(
            id: workId,
            authorId: author.id,
            author: author,
            title: input.title.trim(),
            description: input.description.trim(),
            coverUrl: input.coverUrl ?? 'gradient:0',
            category: input.category,
            contentType: input.contentType,
            tags: input.tags,
            status: input.status,
            readingTimeMinutes: readingMinutes,
            isOfficial: false,
            likesCount: 0,
            viewsCount: 0,
            createdAt: now,
            chapters: chapters,
          );

    if (existingIdx >= 0) {
      _works[existingIdx] = work;
    } else {
      _works.insert(0, work);
    }
    await _store.saveDemoWorks(_works);
    return work;
  }

  @override
  Future<void> deleteWork(String workId) async {
    _works.removeWhere((w) => w.id == workId);
    _comments.removeWhere((c) => c.workId == workId);
    await _store.saveDemoWorks(_works);
    await _store.saveDemoComments(_comments);
  }

  @override
  Future<void> incrementViews(String workId) async {
    final idx = _works.indexWhere((w) => w.id == workId);
    if (idx >= 0) {
      _works[idx] = _works[idx].copyWith(viewsCount: _works[idx].viewsCount + 1);
      await _store.saveDemoWorks(_works);
    }
  }

  @override
  Future<Set<String>> fetchBookmarkIds(String userId) async =>
      _store.loadDemoBookmarks(userId);

  @override
  Future<bool> toggleBookmark(String userId, String workId) async {
    final ids = _store.loadDemoBookmarks(userId);
    final added = ids.add(workId);
    if (!added) ids.remove(workId);
    await _store.saveDemoBookmarks(userId, ids);
    return added;
  }

  @override
  Future<Set<String>> fetchLikedWorkIds(String userId) async =>
      _store.loadDemoLikes(userId);

  @override
  Future<int> toggleLike(String userId, String workId) async {
    final ids = _store.loadDemoLikes(userId);
    final added = ids.add(workId);
    if (!added) ids.remove(workId);
    await _store.saveDemoLikes(userId, ids);

    var updatedCount = 0;
    final idx = _works.indexWhere((w) => w.id == workId);
    if (idx >= 0) {
      final delta = added ? 1 : -1;
      updatedCount = (_works[idx].likesCount + delta).clamp(0, 9999999);
      _works[idx] = _works[idx].copyWith(likesCount: updatedCount);
      await _store.saveDemoWorks(_works);
    }
    return updatedCount;
  }

  @override
  Future<List<WorkComment>> fetchComments(String workId) async {
    return _comments.where((c) => c.workId == workId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<WorkComment> addComment({
    required String workId,
    required UserProfile user,
    required String body,
  }) async {
    final comment = WorkComment(
      id: 'cmt-${_uuid.v4()}',
      workId: workId,
      userId: user.id,
      author: user,
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _comments.insert(0, comment);
    await _store.saveDemoComments(_comments);
    return comment;
  }

  @override
  Future<void> deleteComment(String commentId) async {
    _comments.removeWhere((c) => c.id == commentId);
    await _store.saveDemoComments(_comments);
  }

  @override
  Future<List<ReadingProgress>> fetchReadingProgress(String? userId) async {
    final list = _store.loadReadingProgress()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<void> saveReadingProgress(
    ReadingProgress progress, {
    bool isGuest = false,
  }) async {
    final list = _store.loadReadingProgress();
    list.removeWhere((p) => p.workId == progress.workId);
    list.insert(0, progress);
    await _store.saveReadingProgress(list.take(50).toList());
  }

  String _capitalize(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return 'Kitobxon';
    return trimmed
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

/// Real Supabase (Auth, PostgreSQL, Storage) repozitoriysi.
class SupabaseAppRepository implements AppRepository {
  SupabaseAppRepository(this._client, this._store);

  final SupabaseClient _client;
  final LocalStore _store;
  final Uuid _uuid = const Uuid();

  @override
  bool get isDemoMode => false;

  @override
  Future<UserProfile?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (data == null) {
      final fallback = UserProfile(
        id: user.id,
        username: (user.email ?? 'ijodkor').split('@').first,
        fullName: (user.userMetadata?['full_name'] as String?) ??
            (user.email ?? 'Ijodkor').split('@').first,
        createdAt: DateTime.now(),
      );
      await _client.from('profiles').upsert(fallback.toJson());
      return fallback;
    }
    return UserProfile.fromJson(data);
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final profile = await getCurrentProfile();
    if (profile == null) {
      throw Exception("Profilni yuklashda xatolik yuz berdi.");
    }
    return profile;
  }

  @override
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  }) async {
    final cleanUsername = username.trim().toLowerCase().replaceAll(' ', '_');
    final res = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'username': cleanUsername,
      },
    );
    final user = res.user;
    if (user == null) {
      throw Exception("Ro'yxatdan o'tish amalga oshmadi.");
    }
    if (res.session == null) {
      throw Exception(
        "Hisob yaratildi! Elektron pochtangizga yuborilgan havola orqali tasdiqlab, tizimga kiring.",
      );
    }
    await _client.from('profiles').upsert({
      'id': user.id,
      'username': cleanUsername.isEmpty
          ? 'ijodkor_${user.id.substring(0, 4)}'
          : cleanUsername,
      'full_name': fullName.trim(),
      'bio': '',
    });
    return (await getCurrentProfile())!;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception("Avval tizimga kiring.");

    String? avatarUrl;
    if (avatarBytes != null) {
      final path = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.$avatarExtension';
      await _client.storage.from(AppConfig.avatarsBucket).uploadBinary(
            path,
            avatarBytes,
            fileOptions: const FileOptions(upsert: true),
          );
      avatarUrl = _client.storage.from(AppConfig.avatarsBucket).getPublicUrl(path);
    }

    final updates = <String, dynamic>{
      'full_name': fullName.trim(),
      'username': username.trim().toLowerCase().replaceAll(' ', '_'),
      'bio': bio.trim(),
    };
    if (avatarUrl != null) {
      updates['avatar_url'] = avatarUrl;
    }

    final data = await _client
        .from('profiles')
        .update(updates)
        .eq('id', user.id)
        .select()
        .single();
    return UserProfile.fromJson(data);
  }

  @override
  Future<UserProfile?> getAuthorProfile(String authorId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', authorId)
        .maybeSingle();
    return data == null ? null : UserProfile.fromJson(data);
  }

  @override
  Future<List<Work>> fetchPublishedWorks() async {
    final data = await _client
        .from('works')
        .select('*, profiles!works_author_id_fkey(*), chapters(*)')
        .eq('status', 'published')
        .order('created_at', ascending: false);
    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Work.fromJson)
        .toList();
  }

  @override
  Future<List<Work>> fetchMyWorks(String userId) async {
    final data = await _client
        .from('works')
        .select('*, profiles!works_author_id_fkey(*), chapters(*)')
        .eq('author_id', userId)
        .order('created_at', ascending: false);
    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Work.fromJson)
        .toList();
  }

  @override
  Future<Work> saveWork(WorkDraftInput input, UserProfile author) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception("Avval tizimga kiring.");

    var coverUrl = input.coverUrl;
    if (input.coverBytes != null) {
      final fileName = '${user.id}/cover_${_uuid.v4()}.${input.coverExtension}';
      await _client.storage.from(AppConfig.coversBucket).uploadBinary(
            fileName,
            input.coverBytes!,
            fileOptions: const FileOptions(upsert: true),
          );
      coverUrl = _client.storage.from(AppConfig.coversBucket).getPublicUrl(fileName);
    }

    final totalWords = input.chapters.fold<int>(
      0,
      (sum, c) =>
          sum +
          c.content
              .trim()
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .length,
    );
    final readingMinutes = (totalWords / 180).ceil().clamp(1, 999);

    final payload = <String, dynamic>{
      'author_id': user.id,
      'title': input.title.trim(),
      'description': input.description.trim(),
      'cover_url': coverUrl ?? 'gradient:0',
      'category': input.category,
      'content_type': input.contentType,
      'tags': input.tags,
      'status': input.status,
      'language': 'uz',
      'reading_time_minutes': readingMinutes,
      'updated_at': DateTime.now().toIso8601String(),
    };

    String workId;
    if (input.id != null) {
      workId = input.id!;
      await _client.from('works').update(payload).eq('id', workId);
      await _client.from('chapters').delete().eq('work_id', workId);
    } else {
      final inserted =
          await _client.from('works').insert(payload).select('id').single();
      workId = inserted['id'] as String;
    }

    if (input.chapters.isNotEmpty) {
      final chapterRows = <Map<String, dynamic>>[];
      for (var i = 0; i < input.chapters.length; i++) {
        final ch = input.chapters[i];
        chapterRows.add({
          'work_id': workId,
          'title': ch.title.trim().isEmpty ? '${i + 1}-bob' : ch.title.trim(),
          'content': ch.content,
          'order_index': i,
          'audio_url': ch.audioUrl,
        });
      }
      await _client.from('chapters').insert(chapterRows);
    }

    final fresh = await _client
        .from('works')
        .select('*, profiles!works_author_id_fkey(*), chapters(*)')
        .eq('id', workId)
        .single();
    return Work.fromJson(fresh);
  }

  @override
  Future<void> deleteWork(String workId) async {
    await _client.from('works').delete().eq('id', workId);
  }

  @override
  Future<void> incrementViews(String workId) async {
    try {
      await _client.rpc('increment_work_views', params: {
        'target_work_id': workId,
      });
    } catch (_) {
      // Ko'rishlar sonini oshirish muhim bo'lmagan amal
    }
  }

  @override
  Future<Set<String>> fetchBookmarkIds(String userId) async {
    final data = await _client
        .from('bookmarks')
        .select('work_id')
        .eq('user_id', userId);
    return (data as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['work_id'] as String)
        .toSet();
  }

  @override
  Future<bool> toggleBookmark(String userId, String workId) async {
    final existing = await _client
        .from('bookmarks')
        .select('work_id')
        .eq('user_id', userId)
        .eq('work_id', workId)
        .maybeSingle();
    if (existing != null) {
      await _client
          .from('bookmarks')
          .delete()
          .eq('user_id', userId)
          .eq('work_id', workId);
      return false;
    } else {
      await _client.from('bookmarks').insert({
        'user_id': userId,
        'work_id': workId,
      });
      return true;
    }
  }

  @override
  Future<Set<String>> fetchLikedWorkIds(String userId) async {
    final data = await _client
        .from('likes')
        .select('work_id')
        .eq('user_id', userId);
    return (data as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['work_id'] as String)
        .toSet();
  }

  @override
  Future<int> toggleLike(String userId, String workId) async {
    final existing = await _client
        .from('likes')
        .select('work_id')
        .eq('user_id', userId)
        .eq('work_id', workId)
        .maybeSingle();
    if (existing != null) {
      await _client
          .from('likes')
          .delete()
          .eq('user_id', userId)
          .eq('work_id', workId);
    } else {
      await _client.from('likes').insert({
        'user_id': userId,
        'work_id': workId,
      });
    }
    final work = await _client
        .from('works')
        .select('likes_count')
        .eq('id', workId)
        .single();
    return (work['likes_count'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<List<WorkComment>> fetchComments(String workId) async {
    final data = await _client
        .from('comments')
        .select('*, profiles(*)')
        .eq('work_id', workId)
        .order('created_at', ascending: false);
    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(WorkComment.fromJson)
        .toList();
  }

  @override
  Future<WorkComment> addComment({
    required String workId,
    required UserProfile user,
    required String body,
  }) async {
    final data = await _client
        .from('comments')
        .insert({
          'work_id': workId,
          'user_id': user.id,
          'body': body.trim(),
        })
        .select('*, profiles(*)')
        .single();
    return WorkComment.fromJson(data);
  }

  @override
  Future<void> deleteComment(String commentId) async {
    await _client.from('comments').delete().eq('id', commentId);
  }

  @override
  Future<List<ReadingProgress>> fetchReadingProgress(String? userId) async {
    if (userId == null) {
      return _store.loadReadingProgress()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    final data = await _client
        .from('reading_progress')
        .select()
        .eq('user_id', userId)
        .order('updated_at', ascending: false);
    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(ReadingProgress.fromJson)
        .toList();
  }

  @override
  Future<void> saveReadingProgress(
    ReadingProgress progress, {
    bool isGuest = false,
  }) async {
    // Har doim mahalliy xotirada ham saqlaymiz (tezkor ochilish uchun).
    final list = _store.loadReadingProgress();
    list.removeWhere((p) => p.workId == progress.workId);
    list.insert(0, progress);
    await _store.saveReadingProgress(list.take(50).toList());

    if (!isGuest) {
      try {
        await _client.from('reading_progress').upsert({
          'user_id': progress.userId,
          'work_id': progress.workId,
          'chapter_id': progress.chapterId,
          'scroll_position': progress.scrollPosition,
          'updated_at': progress.updatedAt.toIso8601String(),
        });
      } catch (_) {
        // Offline bo'lsa mahalliy nusxa saqlangan
      }
    }
  }
}
