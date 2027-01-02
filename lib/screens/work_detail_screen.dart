import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';
import '../widgets/auth_prompt_dialog.dart';
import '../widgets/book_cover.dart';
import '../widgets/empty_state.dart';
import '../widgets/official_badge.dart';
import 'author_profile_screen.dart';
import 'reader_screen.dart';
import 'work_editor_screen.dart';

/// Asar tafsilotlari ekrani: Ijodxon rasmiy nishoni, haptic + animatsiyali yurak, boblar, Audio, izohlar.
class WorkDetailScreen extends ConsumerStatefulWidget {
  const WorkDetailScreen({
    super.key,
    required this.workId,
    this.fallbackWork,
  });

  final String workId;
  final Work? fallbackWork;

  @override
  ConsumerState<WorkDetailScreen> createState() => _WorkDetailScreenState();
}

class _WorkDetailScreenState extends ConsumerState<WorkDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _sendingComment = false;
  bool _viewCounted = false;
  double _heartScale = 1.0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Work? _resolveWork(WorksState worksState, UserLibraryState libraryState) {
    final published = worksState.findById(widget.workId);
    if (published != null) return published;
    for (final w in libraryState.myWorks) {
      if (w.id == widget.workId) return w;
    }
    return widget.fallbackWork;
  }

  Future<void> _handleToggleLike(Work work) async {
    final isAuth = ref.read(authProvider).isAuthenticated;
    final allowed = await ensureAuthenticated(
      context,
      isAuthenticated: isAuth,
      reason: "Asarni yoqtirish uchun tizimga kiring yoki hisob yarating.",
    );
    if (!allowed || !mounted) return;
    HapticFeedback.lightImpact();
    setState(() => _heartScale = 1.32);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _heartScale = 1.0);
    });
    try {
      await ref.read(userLibraryProvider.notifier).toggleLike(work.id);
    } catch (e) {
      if (mounted) {
        AppUtils.showMessage(context, AppUtils.friendlyError(e), isError: true);
      }
    }
  }

  Future<void> _handleToggleBookmark(Work work) async {
    final isAuth = ref.read(authProvider).isAuthenticated;
    final allowed = await ensureAuthenticated(
      context,
      isAuthenticated: isAuth,
      reason: "Asarni saqlanganlarga qo'shish uchun tizimga kiring.",
    );
    if (!allowed || !mounted) return;
    HapticFeedback.selectionClick();
    try {
      final added =
          await ref.read(userLibraryProvider.notifier).toggleBookmark(work.id);
      if (mounted) {
        AppUtils.showMessage(
          context,
          added
              ? "Asar saqlanganlarga qo'shildi"
              : "Asar saqlanganlardan olib tashlandi",
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showMessage(context, AppUtils.friendlyError(e), isError: true);
      }
    }
  }

  Future<void> _handleAddComment(Work work) async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final isAuth = ref.read(authProvider).isAuthenticated;
    final allowed = await ensureAuthenticated(
      context,
      isAuthenticated: isAuth,
      reason: "Izoh qoldirish uchun tizimga kiring yoki hisob yarating.",
    );
    if (!allowed || !mounted) return;

    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() => _sendingComment = true);
    try {
      await ref.read(appRepositoryProvider).addComment(
            workId: work.id,
            user: user,
            body: text,
          );
      _commentController.clear();
      ref.invalidate(workCommentsProvider(work.id));
      if (mounted) AppUtils.showMessage(context, "Izohingiz qo'shildi");
    } catch (e) {
      if (mounted) {
        AppUtils.showMessage(context, AppUtils.friendlyError(e), isError: true);
      }
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  void _openReader(Work work, {String? chapterId, double scrollOffset = 0}) {
    if (work.chapters.isEmpty) {
      AppUtils.showMessage(context, "Bu asarda hali boblar qo'shilmagan.");
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          work: work,
          initialChapterId: chapterId,
          initialScrollOffset: scrollOffset,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final worksState = ref.watch(worksProvider);
    final libraryState = ref.watch(userLibraryProvider);
    final authUser = ref.watch(authProvider).user;
    final work = _resolveWork(worksState, libraryState);

    if (work == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Asar')),
        body: const EmptyStateView(
          icon: Icons.menu_book_outlined,
          title: 'Asar topilmadi',
          subtitle:
              "Bu asar o'chirilgan yoki hali nashr etilmagan bo'lishi mumkin.",
        ),
      );
    }

    if (!_viewCounted && work.isPublished) {
      _viewCounted = true;
      Future.microtask(
        () => ref.read(worksProvider.notifier).incrementViews(work.id),
      );
    }

    final isOwner = authUser?.id == work.authorId && !work.isOfficial;
    final isLiked = libraryState.likedWorkIds.contains(work.id);
    final isBookmarked = libraryState.bookmarkIds.contains(work.id);
    final progress = libraryState.progressFor(work.id);
    final commentsAsync = ref.watch(workCommentsProvider(work.id));
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(work.contentType),
          actions: [
            if (isOwner)
              IconButton(
                tooltip: 'Asarni tahrirlash',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WorkEditorScreen(existingWork: work),
                    ),
                  );
                },
              ),
            IconButton(
              tooltip: isBookmarked ? 'Saqlangandan olish' : 'Saqlash',
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? colors.primary : null,
              ),
              onPressed: () => _handleToggleBookmark(work),
            ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BookCover(
                          title: work.title,
                          authorName: work.authorName,
                          coverUrl: work.coverUrl,
                          seed: work.id,
                          width: 118,
                          height: 177, // 2:3 nisbat
                          borderRadius: 14,
                          isOfficial: work.isOfficial,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  WorkOriginBadge(isOfficial: work.isOfficial),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      work.category,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (work.isDraft)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.secondary
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Qoralama',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.secondary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                work.title,
                                style: AppTheme.serifStyle(
                                  color: colors.onSurface,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  height: 1.22,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Muallif (author_name yoki profil nomi)
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: work.isOfficial
                                    ? null
                                    : () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => AuthorProfileScreen(
                                              authorId: work.authorId,
                                              initialProfile: work.author,
                                            ),
                                          ),
                                        ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor: work.isOfficial
                                            ? WorkOriginBadge.gold
                                                .withValues(alpha: 0.2)
                                            : colors.primary
                                                .withValues(alpha: 0.14),
                                        child: Text(
                                          AppUtils.initialsFromName(
                                            work.authorName,
                                          ),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: work.isOfficial
                                                ? WorkOriginBadge.goldDark
                                                : colors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          work.authorName,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (!work.isOfficial)
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: colors.primary,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                children: [
                                  _MiniStat(
                                    icon: Icons.favorite_rounded,
                                    color: isLiked
                                        ? Colors.redAccent
                                        : colors.secondary,
                                    text: AppUtils.formatCount(work.likesCount),
                                  ),
                                  _MiniStat(
                                    icon: Icons.visibility_outlined,
                                    color: colors.onSurfaceVariant,
                                    text: AppUtils.formatCount(work.viewsCount),
                                  ),
                                  _MiniStat(
                                    icon: Icons.schedule_rounded,
                                    color: colors.onSurfaceVariant,
                                    text: '~${work.readingTimeMinutes} daq',
                                  ),
                                  _MiniStat(
                                    icon: Icons.translate_rounded,
                                    color: colors.onSurfaceVariant,
                                    text: work.languageLabel,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // O'qish, Yoqtirish (animatsiyali yurak + haptic) va Saqlash tugmalari
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openReader(
                              work,
                              chapterId: progress?.chapterId,
                              scrollOffset: progress?.scrollPosition ?? 0,
                            ),
                            icon: const Icon(Icons.menu_book_rounded),
                            label: Text(
                              progress != null
                                  ? 'Davom ettirish'
                                  : "O'qishni boshlash",
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filledTonal(
                          tooltip: isLiked ? 'Yoqtirishni olish' : 'Yoqtirish',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            backgroundColor: isLiked
                                ? Colors.redAccent.withValues(alpha: 0.14)
                                : null,
                          ),
                          onPressed: () => _handleToggleLike(work),
                          icon: AnimatedScale(
                            scale: _heartScale,
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color:
                                  isLiked ? Colors.redAccent : colors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip:
                              isBookmarked ? 'Saqlangandan olish' : 'Saqlash',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            backgroundColor: isBookmarked
                                ? colors.primary.withValues(alpha: 0.14)
                                : null,
                          ),
                          onPressed: () => _handleToggleBookmark(work),
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked
                                ? colors.primary
                                : colors.onSurface,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Text(
                      work.description.isNotEmpty
                          ? work.description
                          : "Muallif bu asar haqida qisqa tavsif kiritmagan.",
                      style: textTheme.bodyLarge?.copyWith(height: 1.55),
                    ),
                    if (work.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: work.tags
                            .map(
                              (tag) => InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  ref
                                      .read(searchFilterProvider.notifier)
                                      .setQuery(tag);
                                  ref
                                      .read(navTabIndexProvider.notifier)
                                      .setTab(1);
                                  Navigator.of(context).popUntil(
                                    (route) => route.isFirst,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '#$tag',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarHeaderDelegate(
                TabBar(
                  indicatorColor: colors.primary,
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  tabs: [
                    Tab(text: 'Boblar (${work.chapters.length})'),
                    const Tab(text: 'Audio'),
                    Tab(
                      text: commentsAsync.value != null
                          ? 'Izohlar (${commentsAsync.value!.length})'
                          : 'Izohlar',
                    ),
                  ],
                ),
                Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ],
          body: TabBarView(
            children: [
              // 1. Boblar ro'yxati
              work.chapters.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.article_outlined,
                      title: "Boblar hali qo'shilmagan",
                      subtitle: "Muallif tez orada yangi boblarni yuklaydi.",
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: work.chapters.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final chapter = work.chapters[index];
                        final isCurrent = progress?.chapterId == chapter.id;
                        final readMins =
                            AppUtils.estimateReadingMinutes(chapter.content);

                        return Card(
                          color: isCurrent
                              ? colors.primary.withValues(alpha: 0.08)
                              : null,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isCurrent
                                  ? colors.primary
                                  : colors.surfaceContainerHighest,
                              foregroundColor: isCurrent
                                  ? colors.onPrimary
                                  : colors.onSurface,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              chapter.title,
                              style: AppTheme.serifStyle(
                                color: colors.onSurface,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              isCurrent
                                  ? "Oxirgi o'qilgan · ~$readMins daqiqa"
                                  : "~$readMins daqiqa mutolaa",
                              style: textTheme.bodySmall?.copyWith(
                                color: isCurrent
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                            trailing: Icon(
                              chapter.hasAudio
                                  ? Icons.headphones_rounded
                                  : Icons.chevron_right_rounded,
                              color: colors.primary,
                            ),
                            onTap: () => _openReader(
                              work,
                              chapterId: chapter.id,
                              scrollOffset:
                                  isCurrent ? progress!.scrollPosition : 0,
                            ),
                          ),
                        );
                      },
                    ),

              // 2. Audio versiya placeholder
              _AudioPlaceholderTab(work: work),

              // 3. Izohlar
              Column(
                children: [
                  Expanded(
                    child: commentsAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => EmptyStateView(
                        icon: Icons.error_outline_rounded,
                        title: "Izohlarni yuklab bo'lmadi",
                        subtitle: AppUtils.friendlyError(e),
                        actionLabel: 'Qayta urinish',
                        onAction: () =>
                            ref.invalidate(workCommentsProvider(work.id)),
                      ),
                      data: (comments) {
                        if (comments.isEmpty) {
                          return const EmptyStateView(
                            icon: Icons.chat_bubble_outline_rounded,
                            title: "Hozircha izohlar yo'q",
                            subtitle:
                                "Birinchi bo'lib asar haqida fikringizni bildiring!",
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: comments.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            final canDelete = authUser?.id == comment.userId;
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: colors.primary
                                              .withValues(alpha: 0.14),
                                          child: Text(
                                            AppUtils.initialsFromName(
                                              comment.authorName,
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: colors.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                comment.authorName,
                                                style: textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                AppUtils.formatRelativeTime(
                                                  comment.createdAt,
                                                ),
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (canDelete)
                                          IconButton(
                                            tooltip: "Izohni o'chirish",
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 19,
                                            ),
                                            onPressed: () async {
                                              await ref
                                                  .read(appRepositoryProvider)
                                                  .deleteComment(comment.id);
                                              ref.invalidate(
                                                workCommentsProvider(work.id),
                                              );
                                            },
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      comment.body,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          top: BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              minLines: 1,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText: 'Fikringizni yozing...',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            tooltip: 'Yuborish',
                            onPressed: _sendingComment
                                ? null
                                : () => _handleAddComment(work),
                            icon: _sendingComment
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioPlaceholderTab extends StatelessWidget {
  const _AudioPlaceholderTab({required this.work});

  final Work work;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasAnyAudio =
        work.hasAudio || work.chapters.any((ch) => ch.hasAudio);

    if (!hasAnyAudio) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.headphones_rounded,
                    size: 34,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Audio versiya tez orada',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  "Bu asarning audio kitob shakli hozircha tayyorlanmoqda. Audio fayl qo'shilganda shu bo'limdan to'g'ridan-to'g'ri tinglashingiz mumkin bo'ladi.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: work.chapters.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final chapter = work.chapters[index];
        return Card(
          child: ListTile(
            leading: Icon(
              chapter.hasAudio
                  ? Icons.play_circle_fill_rounded
                  : Icons.hourglass_empty_rounded,
              color:
                  chapter.hasAudio ? colors.primary : colors.onSurfaceVariant,
            ),
            title: Text(chapter.title),
            subtitle: Text(
              chapter.hasAudio
                  ? 'Audio fayl mavjud'
                  : 'Audio versiya tez orada',
            ),
            onTap: () {
              AppUtils.showMessage(
                context,
                chapter.hasAudio
                    ? 'Audio pleyer keyingi yangilanishda faollashtiriladi.'
                    : "Bu bob uchun audio versiya tez orada qo'shiladi.",
              );
            },
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.5, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  _TabBarHeaderDelegate(this.tabBar, this.backgroundColor);

  final TabBar tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarHeaderDelegate oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor;
  }
}
