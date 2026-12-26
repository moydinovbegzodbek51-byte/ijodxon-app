import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme.dart';
import '../models/comment.dart';
import '../models/profile.dart';
import '../models/reading_progress.dart';
import '../models/work.dart';

/// Qurilma xotirasida saqlanadigan sozlamalar va demo rejim ma'lumotlari.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kThemeMode = 'ijodxon_theme_mode';
  static const _kFontSize = 'ijodxon_reader_font_size';
  static const _kLineHeight = 'ijodxon_reader_line_height';
  static const _kHasSeenWelcome = 'ijodxon_has_seen_welcome';
  static const _kDemoUser = 'ijodxon_demo_user';
  static const _kDemoWorks = 'ijodxon_demo_works';
  static const _kDemoComments = 'ijodxon_demo_comments';
  static const _kDemoBookmarks = 'ijodxon_demo_bookmarks';
  static const _kDemoLikes = 'ijodxon_demo_likes';
  static const _kReadingProgress = 'ijodxon_reading_progress';

  static Future<LocalStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore(prefs);
  }

  // --- Mavzu va o'qish sozlamalari ---
  ReadingThemeMode get themeMode =>
      ReadingThemeMode.fromKey(_prefs.getString(_kThemeMode));

  Future<void> setThemeMode(ReadingThemeMode mode) =>
      _prefs.setString(_kThemeMode, mode.storageKey);

  double get readerFontSize => _prefs.getDouble(_kFontSize) ?? 18.0;

  Future<void> setReaderFontSize(double size) =>
      _prefs.setDouble(_kFontSize, size.clamp(14.0, 28.0));

  double get readerLineHeight => _prefs.getDouble(_kLineHeight) ?? 1.65;

  Future<void> setReaderLineHeight(double height) =>
      _prefs.setDouble(_kLineHeight, height.clamp(1.25, 2.2));

  bool get hasSeenWelcome => _prefs.getBool(_kHasSeenWelcome) ?? false;

  Future<void> setHasSeenWelcome(bool value) =>
      _prefs.setBool(_kHasSeenWelcome, value);

  // --- O'qish tarixi (mahalliy zaxira / mehmon rejimi) ---
  List<ReadingProgress> loadReadingProgress() {
    final raw = _prefs.getString(_kReadingProgress);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ReadingProgress.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReadingProgress(List<ReadingProgress> list) {
    return _prefs.setString(
      _kReadingProgress,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  // --- Demo rejim saqlash ---
  UserProfile? loadDemoUser() {
    final raw = _prefs.getString(_kDemoUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDemoUser(UserProfile? user) async {
    if (user == null) {
      await _prefs.remove(_kDemoUser);
    } else {
      await _prefs.setString(_kDemoUser, jsonEncode(user.toJson()));
    }
  }

  List<Work>? loadDemoWorks() {
    final raw = _prefs.getString(_kDemoWorks);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Work.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDemoWorks(List<Work> works) {
    return _prefs.setString(
      _kDemoWorks,
      jsonEncode(works.map((w) => w.toJson(includeRelations: true)).toList()),
    );
  }

  List<WorkComment>? loadDemoComments() {
    final raw = _prefs.getString(_kDemoComments);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(WorkComment.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDemoComments(List<WorkComment> comments) {
    return _prefs.setString(
      _kDemoComments,
      jsonEncode(comments.map((c) => c.toJson(includeAuthor: true)).toList()),
    );
  }

  Set<String> loadDemoBookmarks(String userId) {
    return (_prefs.getStringList('${_kDemoBookmarks}_$userId') ?? []).toSet();
  }

  Future<void> saveDemoBookmarks(String userId, Set<String> ids) {
    return _prefs.setStringList('${_kDemoBookmarks}_$userId', ids.toList());
  }

  Set<String> loadDemoLikes(String userId) {
    return (_prefs.getStringList('${_kDemoLikes}_$userId') ?? []).toSet();
  }

  Future<void> saveDemoLikes(String userId, Set<String> ids) {
    return _prefs.setStringList('${_kDemoLikes}_$userId', ids.toList());
  }
}
