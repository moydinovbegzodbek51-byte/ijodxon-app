import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/comment.dart';
import '../models/profile.dart';
import '../models/reading_progress.dart';
import '../models/work.dart';
import '../services/app_repository.dart';
import '../services/local_store.dart';

/// Asosiy servis provayderlari (`main.dart` da override qilinadi).
final localStoreProvider = Provider<LocalStore>((ref) {
  throw UnimplementedError('localStoreProvider override qilinmagan');
});

final appRepositoryProvider = Provider<AppRepository>((ref) {
  throw UnimplementedError('appRepositoryProvider override qilinmagan');
});

/// Ilova mavzusi va o'qish sozlamalari holati.
class ReaderSettings {
  const ReaderSettings({
    required this.themeMode,
    required this.fontSize,
    required this.lineHeight,
  });

  final ReadingThemeMode themeMode;
  final double fontSize;
  final double lineHeight;

  ReaderSettings copyWith({
    ReadingThemeMode? themeMode,
    double? fontSize,
    double? lineHeight,
  }) {
    return ReaderSettings(
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
    );
  }
}

class ReaderSettingsNotifier extends Notifier<ReaderSettings> {
  @override
  ReaderSettings build() {
    final store = ref.watch(localStoreProvider);
    return ReaderSettings(
      themeMode: store.themeMode,
      fontSize: store.readerFontSize,
      lineHeight: store.readerLineHeight,
    );
  }

  Future<void> setThemeMode(ReadingThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(localStoreProvider).setThemeMode(mode);
  }

  Future<void> setFontSize(double size) async {
    final clamped = size.clamp(14.0, 28.0);
    state = state.copyWith(fontSize: clamped);
    await ref.read(localStoreProvider).setReaderFontSize(clamped);
  }

  Future<void> setLineHeight(double height) async {
    final clamped = height.clamp(1.25, 2.2);
    state = state.copyWith(lineHeight: clamped);
    await ref.read(localStoreProvider).setReaderLineHeight(clamped);
  }
}

final readerSettingsProvider =
    NotifierProvider<ReaderSettingsNotifier, ReaderSettings>(
  ReaderSettingsNotifier.new,
);

/// Foydalanuvchi boshlang'ich kirish ekranini ko'rgan-ko'rmaganligi (mehmon rejimi).
class GuestGateNotifier extends Notifier<bool> {
  @override
  bool build() {
    final store = ref.watch(localStoreProvider);
    return store.hasSeenWelcome;
  }

  Future<void> enterAsGuest() async {
    state = true;
    await ref.read(localStoreProvider).setHasSeenWelcome(true);
  }
}

final hasEnteredAppProvider = NotifierProvider<GuestGateNotifier, bool>(
  GuestGateNotifier.new,
);

/// Pastki navigatsiya tanlangan tab indeksi.
class NavTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

final navTabIndexProvider = NotifierProvider<NavTabNotifier, int>(
  NavTabNotifier.new,
);

/// Autentifikatsiya holati.
class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
  });

  final UserProfile? user;
  final bool isLoading;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserProfile? user,
    bool clearUser = false,
    bool? isLoading,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(restoreSession);
    return const AuthState(isLoading: true);
  }

  Future<void> restoreSession() async {
    try {
      final profile = await ref.read(appRepositoryProvider).getCurrentProfile();
      state = AuthState(user: profile, isLoading: false);
      await ref.read(userLibraryProvider.notifier).refresh();
    } catch (_) {
      state = const AuthState(isLoading: false);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final profile = await ref.read(appRepositoryProvider).signIn(
            email: email,
            password: password,
          );
      state = AuthState(user: profile, isLoading: false);
      await ref.read(hasEnteredAppProvider.notifier).enterAsGuest();
      await ref.read(userLibraryProvider.notifier).refresh();
      await ref.read(worksProvider.notifier).refresh();
    } catch (_) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final profile = await ref.read(appRepositoryProvider).signUp(
            email: email,
            password: password,
            fullName: fullName,
            username: username,
          );
      state = AuthState(user: profile, isLoading: false);
      await ref.read(hasEnteredAppProvider.notifier).enterAsGuest();
      await ref.read(userLibraryProvider.notifier).refresh();
      await ref.read(worksProvider.notifier).refresh();
    } catch (_) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String username,
    required String bio,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
  }) async {
    final updated = await ref.read(appRepositoryProvider).updateProfile(
          fullName: fullName,
          username: username,
          bio: bio,
          avatarBytes: avatarBytes,
          avatarExtension: avatarExtension,
        );
    state = AuthState(user: updated, isLoading: false);
    await ref.read(worksProvider.notifier).refresh();
    await ref.read(userLibraryProvider.notifier).refresh();
  }

  Future<void> signOut() async {
    await ref.read(appRepositoryProvider).signOut();
    state = const AuthState(isLoading: false);
    await ref.read(userLibraryProvider.notifier).refresh();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

/// Barcha nashr etilgan asarlar ro'yxati.
class WorksState {
  const WorksState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  final List<Work> items;
  final bool isLoading;
  final String? error;

  List<Work> get officialWorks =>
      items.where((w) => w.isOfficial).toList()
        ..sort((a, b) => (b.likesCount * 2 + b.viewsCount)
            .compareTo(a.likesCount * 2 + a.viewsCount));

  List<Work> get communityWorks =>
      items.where((w) => !w.isOfficial).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Work> get milliyWorks =>
      items
          .where(
            (w) =>
                w.category == 'Milliy adabiyot' ||
                w.category == 'Mumtoz adabiyot',
          )
          .toList()
        ..sort((a, b) => b.likesCount.compareTo(a.likesCount));

  List<Work> get jahonWorks =>
      items.where((w) => w.category == 'Jahon adabiyoti').toList()
        ..sort((a, b) => b.likesCount.compareTo(a.likesCount));

  List<Work> get newestWorks => [...items]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Work> get popularWorks => [...items]
    ..sort((a, b) => (b.likesCount * 2 + b.viewsCount)
        .compareTo(a.likesCount * 2 + a.viewsCount));

  List<Work> get featuredWorks {
    final official = officialWorks;
    return (official.isNotEmpty ? official : popularWorks).take(4).toList();
  }

  Work? findById(String id) {
    for (final w in items) {
      if (w.id == id) return w;
    }
    return null;
  }

  WorksState copyWith({
    List<Work>? items,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return WorksState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class WorksNotifier extends Notifier<WorksState> {
  @override
  WorksState build() {
    Future.microtask(refresh);
    return const WorksState(isLoading: true);
  }

  Future<void> refresh() async {
    try {
      final works = await ref.read(appRepositoryProvider).fetchPublishedWorks();
      state = WorksState(items: works, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateWorkInMemory(Work updated) {
    final idx = state.items.indexWhere((w) => w.id == updated.id);
    if (updated.isPublished) {
      if (idx >= 0) {
        final next = [...state.items];
        next[idx] = updated;
        state = state.copyWith(items: next);
      } else {
        state = state.copyWith(items: [updated, ...state.items]);
      }
    } else if (idx >= 0) {
      final next = [...state.items]..removeAt(idx);
      state = state.copyWith(items: next);
    }
  }

  void removeWorkInMemory(String workId) {
    state = state.copyWith(
      items: state.items.where((w) => w.id != workId).toList(),
    );
  }

  Future<void> incrementViews(String workId) async {
    await ref.read(appRepositoryProvider).incrementViews(workId);
    final idx = state.items.indexWhere((w) => w.id == workId);
    if (idx >= 0) {
      final next = [...state.items];
      next[idx] = next[idx].copyWith(viewsCount: next[idx].viewsCount + 1);
      state = state.copyWith(items: next);
    }
  }

  void updateLikeCount(String workId, int newLikesCount) {
    final idx = state.items.indexWhere((w) => w.id == workId);
    if (idx >= 0) {
      final next = [...state.items];
      next[idx] = next[idx].copyWith(likesCount: newLikesCount);
      state = state.copyWith(items: next);
    }
  }
}

final worksProvider = NotifierProvider<WorksNotifier, WorksState>(
  WorksNotifier.new,
);

/// Foydalanuvchining kutubxonasi: mening ijodlarim, saqlanganlar, yoqtirishlar, o'qish tarixi.
class UserLibraryState {
  const UserLibraryState({
    this.myWorks = const [],
    this.bookmarkIds = const {},
    this.likedWorkIds = const {},
    this.readingProgress = const [],
    this.isLoading = false,
  });

  final List<Work> myWorks;
  final Set<String> bookmarkIds;
  final Set<String> likedWorkIds;
  final List<ReadingProgress> readingProgress;
  final bool isLoading;

  ReadingProgress? progressFor(String workId) {
    for (final p in readingProgress) {
      if (p.workId == workId) return p;
    }
    return null;
  }

  UserLibraryState copyWith({
    List<Work>? myWorks,
    Set<String>? bookmarkIds,
    Set<String>? likedWorkIds,
    List<ReadingProgress>? readingProgress,
    bool? isLoading,
  }) {
    return UserLibraryState(
      myWorks: myWorks ?? this.myWorks,
      bookmarkIds: bookmarkIds ?? this.bookmarkIds,
      likedWorkIds: likedWorkIds ?? this.likedWorkIds,
      readingProgress: readingProgress ?? this.readingProgress,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserLibraryNotifier extends Notifier<UserLibraryState> {
  @override
  UserLibraryState build() {
    Future.microtask(refresh);
    return const UserLibraryState(isLoading: true);
  }

  Future<void> refresh() async {
    final repo = ref.read(appRepositoryProvider);
    final user = ref.read(authProvider).user;

    try {
      final progress = await repo.fetchReadingProgress(user?.id);
      if (user == null) {
        state = UserLibraryState(
          myWorks: const [],
          bookmarkIds: const {},
          likedWorkIds: const {},
          readingProgress: progress,
          isLoading: false,
        );
        return;
      }

      final results = await Future.wait([
        repo.fetchMyWorks(user.id),
        repo.fetchBookmarkIds(user.id),
        repo.fetchLikedWorkIds(user.id),
      ]);

      state = UserLibraryState(
        myWorks: results[0] as List<Work>,
        bookmarkIds: results[1] as Set<String>,
        likedWorkIds: results[2] as Set<String>,
        readingProgress: progress,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<Work> saveWork(WorkDraftInput input) async {
    final user = ref.read(authProvider).user;
    if (user == null) throw Exception("Avval tizimga kiring.");

    final saved = await ref.read(appRepositoryProvider).saveWork(input, user);
    final nextMyWorks = [...state.myWorks];
    final idx = nextMyWorks.indexWhere((w) => w.id == saved.id);
    if (idx >= 0) {
      nextMyWorks[idx] = saved;
    } else {
      nextMyWorks.insert(0, saved);
    }
    state = state.copyWith(myWorks: nextMyWorks);
    ref.read(worksProvider.notifier).updateWorkInMemory(saved);
    return saved;
  }

  Future<void> deleteWork(String workId) async {
    await ref.read(appRepositoryProvider).deleteWork(workId);
    state = state.copyWith(
      myWorks: state.myWorks.where((w) => w.id != workId).toList(),
      bookmarkIds: {...state.bookmarkIds}..remove(workId),
      likedWorkIds: {...state.likedWorkIds}..remove(workId),
      readingProgress:
          state.readingProgress.where((p) => p.workId != workId).toList(),
    );
    ref.read(worksProvider.notifier).removeWorkInMemory(workId);
  }

  Future<bool> toggleBookmark(String workId) async {
    final user = ref.read(authProvider).user;
    if (user == null) throw Exception("Avval tizimga kiring.");

    final added =
        await ref.read(appRepositoryProvider).toggleBookmark(user.id, workId);
    final next = {...state.bookmarkIds};
    if (added) {
      next.add(workId);
    } else {
      next.remove(workId);
    }
    state = state.copyWith(bookmarkIds: next);
    return added;
  }

  Future<bool> toggleLike(String workId) async {
    final user = ref.read(authProvider).user;
    if (user == null) throw Exception("Avval tizimga kiring.");

    final wasLiked = state.likedWorkIds.contains(workId);
    final newCount =
        await ref.read(appRepositoryProvider).toggleLike(user.id, workId);
    final next = {...state.likedWorkIds};
    if (wasLiked) {
      next.remove(workId);
    } else {
      next.add(workId);
    }
    state = state.copyWith(likedWorkIds: next);
    ref.read(worksProvider.notifier).updateLikeCount(workId, newCount);
    final myIdx = state.myWorks.indexWhere((w) => w.id == workId);
    if (myIdx >= 0) {
      final nextMy = [...state.myWorks];
      nextMy[myIdx] = nextMy[myIdx].copyWith(likesCount: newCount);
      state = state.copyWith(myWorks: nextMy);
    }
    return !wasLiked;
  }

  Future<void> saveProgress({
    required String workId,
    required String chapterId,
    required double scrollPosition,
  }) async {
    final user = ref.read(authProvider).user;
    final progress = ReadingProgress(
      userId: user?.id ?? 'guest',
      workId: workId,
      chapterId: chapterId,
      scrollPosition: scrollPosition,
      updatedAt: DateTime.now(),
    );

    final nextList = [...state.readingProgress]
      ..removeWhere((p) => p.workId == workId)
      ..insert(0, progress);
    state = state.copyWith(readingProgress: nextList);

    await ref.read(appRepositoryProvider).saveReadingProgress(
          progress,
          isGuest: user == null,
        );
  }
}

final userLibraryProvider =
    NotifierProvider<UserLibraryNotifier, UserLibraryState>(
  UserLibraryNotifier.new,
);

/// Qidiruv va filter holati.
class SearchFilterState {
  const SearchFilterState({
    this.query = '',
    this.category = AppConstants.allCategory,
    this.contentType = 'Barchasi',
    this.sourceFilter = AppConstants.filterAllSources,
  });

  final String query;
  final String category;
  final String contentType;
  final String sourceFilter;

  SearchFilterState copyWith({
    String? query,
    String? category,
    String? contentType,
    String? sourceFilter,
  }) {
    return SearchFilterState(
      query: query ?? this.query,
      category: category ?? this.category,
      contentType: contentType ?? this.contentType,
      sourceFilter: sourceFilter ?? this.sourceFilter,
    );
  }
}

class SearchFilterNotifier extends Notifier<SearchFilterState> {
  @override
  SearchFilterState build() => const SearchFilterState();

  void setQuery(String query) => state = state.copyWith(query: query);
  void setCategory(String category) => state = state.copyWith(category: category);
  void setContentType(String type) => state = state.copyWith(contentType: type);
  void setSourceFilter(String source) =>
      state = state.copyWith(sourceFilter: source);
  void clearFilters() => state = const SearchFilterState();
}

final searchFilterProvider =
    NotifierProvider<SearchFilterNotifier, SearchFilterState>(
  SearchFilterNotifier.new,
);

final filteredWorksProvider = Provider<List<Work>>((ref) {
  final works = ref.watch(worksProvider).items;
  final filter = ref.watch(searchFilterProvider);
  final q = filter.query.trim().toLowerCase();

  return works.where((w) {
    if (filter.sourceFilter == AppConstants.filterOfficial && !w.isOfficial) {
      return false;
    }
    if (filter.sourceFilter == AppConstants.filterCommunity && w.isOfficial) {
      return false;
    }
    if (filter.category != AppConstants.allCategory &&
        w.category != filter.category) {
      return false;
    }
    if (filter.contentType != 'Barchasi' &&
        w.contentType != filter.contentType) {
      return false;
    }
    if (q.isEmpty) return true;
    final matchesTitle = w.title.toLowerCase().contains(q);
    final matchesAuthor = w.authorName.toLowerCase().contains(q);
    final matchesCategory = w.category.toLowerCase().contains(q);
    final matchesTags = w.tags.any((t) => t.toLowerCase().contains(q));
    return matchesTitle || matchesAuthor || matchesCategory || matchesTags;
  }).toList();
});

/// Asar izohlari provayderi.
final workCommentsProvider =
    FutureProvider.family<List<WorkComment>, String>((ref, workId) async {
  return ref.read(appRepositoryProvider).fetchComments(workId);
});

/// Muallif profili provayderi.
final authorProfileProvider =
    FutureProvider.family<UserProfile?, String>((ref, authorId) async {
  return ref.read(appRepositoryProvider).getAuthorProfile(authorId);
});
