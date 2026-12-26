import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../core/constants.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';
import '../widgets/book_cover.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/theme_selector_sheet.dart';
import '../widgets/work_card.dart';
import 'reader_screen.dart';
import 'work_detail_screen.dart';

/// Bosh sahifa: tavsiya etilgan banner, kategoriyalar, Yangi qo'shilganlar va Ommabop.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.90);
  int _bannerIndex = 0;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _openWork(Work work) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkDetailScreen(workId: work.id)),
    );
  }

  void _openCategory(String category) {
    ref.read(searchFilterProvider.notifier).setCategory(category);
    ref.read(navTabIndexProvider.notifier).setTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final worksState = ref.watch(worksProvider);
    final libraryState = ref.watch(userLibraryProvider);
    final settings = ref.watch(readerSettingsProvider);
    final isDemo = ref.watch(appRepositoryProvider).isDemoMode;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final featured = worksState.featuredWorks;
    final newest = worksState.newestWorks;
    final popular = worksState.popularWorks;

    // Davom ettirish uchun oxirgi o'qilgan asar
    Work? continueWork;
    String? continueChapterId;
    double continueScroll = 0;
    if (libraryState.readingProgress.isNotEmpty) {
      final latest = libraryState.readingProgress.first;
      continueWork = worksState.findById(latest.workId);
      if (continueWork != null) {
        continueChapterId = latest.chapterId;
        continueScroll = latest.scrollPosition;
      }
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(worksProvider.notifier).refresh();
            await ref.read(userLibraryProvider.notifier).refresh();
          },
          child: CustomScrollView(
            slivers: [
              // Yuqori sarlavha
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: colors.onPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConfig.appName,
                              style: textTheme.titleLarge?.copyWith(
                                fontFamily: 'serif',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              isDemo
                                  ? "Demo kutubxona · Bepul mutolaa"
                                  : AppConfig.appTagline,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: "Mavzuni o'zgartirish",
                        onPressed: () => showThemeSelectorSheet(context),
                        icon: Icon(settings.themeMode.icon),
                      ),
                    ],
                  ),
                ),
              ),

              if (worksState.isLoading && worksState.items.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (worksState.items.isEmpty)
                SliverFillRemaining(
                  child: EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: "Hozircha asarlar yo'q",
                    subtitle:
                        "Birinchi bo'lib o'z kitobingiz, she'ringiz yoki hikoyangizni nashr eting!",
                    actionLabel: "Ijod qilish",
                    onAction: () =>
                        ref.read(navTabIndexProvider.notifier).setTab(2),
                  ),
                )
              else ...[
                // Tavsiya etilgan banner karuseli
                if (featured.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 220,
                          child: PageView.builder(
                            controller: _bannerController,
                            itemCount: featured.length,
                            onPageChanged: (i) =>
                                setState(() => _bannerIndex = i),
                            itemBuilder: (context, index) {
                              final work = featured[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: _FeaturedBannerCard(
                                  work: work,
                                  onTap: () => _openWork(work),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(featured.length, (i) {
                            final active = i == _bannerIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? colors.primary
                                    : colors.onSurface.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                // Mutolaani davom ettirish kartochkasi
                if (continueWork != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                      child: Card(
                        color: colors.primary.withValues(alpha: 0.08),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  work: continueWork!,
                                  initialChapterId: continueChapterId,
                                  initialScrollOffset: continueScroll,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                BookCover(
                                  title: continueWork.title,
                                  authorName: continueWork.authorName,
                                  coverUrl: continueWork.coverUrl,
                                  seed: continueWork.id,
                                  width: 48,
                                  height: 68,
                                  borderRadius: 9,
                                  showText: false,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Mutolaani davom ettirish",
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        continueWork.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        continueWork.authorName,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ReaderScreen(
                                          work: continueWork!,
                                          initialChapterId: continueChapterId,
                                          initialScrollOffset: continueScroll,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                                  label: const Text("O'qish"),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Kategoriyalar
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),
                      SectionHeader(
                        title: 'Kategoriyalar',
                        actionLabel: 'Barchasi',
                        onAction: () => _openCategory(AppConstants.allCategory),
                      ),
                      SizedBox(
                        height: 92,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: AppConstants.categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final category = AppConstants.categories[index];
                            return _CategoryTile(
                              label: category,
                              icon: AppConstants.categoryIcon(category),
                              onTap: () => _openCategory(category),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Yangi qo'shilganlar
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      SectionHeader(
                        title: "Yangi qo'shilganlar",
                        actionLabel: 'Barchasi',
                        onAction: () => _openCategory(AppConstants.allCategory),
                      ),
                      SizedBox(
                        height: 270,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: newest.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final work = newest[index];
                            return WorkPosterCard(
                              work: work,
                              onTap: () => _openWork(work),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Ommabop
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      SectionHeader(
                        title: 'Ommabop',
                        actionLabel: 'Barchasi',
                        onAction: () => _openCategory(AppConstants.allCategory),
                      ),
                      SizedBox(
                        height: 270,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: popular.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final work = popular[index];
                            return WorkPosterCard(
                              work: work,
                              onTap: () => _openWork(work),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Ijodga chorlovchi banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colors.primary,
                            colors.primary.withValues(alpha: 0.78),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "O'z asaringizni ulashing!",
                                  style: textTheme.titleMedium?.copyWith(
                                    color: colors.onPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Hikoya, she'r yoki kitob yozing va minglab kitobxonlarga bepul taqdim eting.",
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onPrimary.withValues(alpha: 0.88),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colors.surface,
                                    foregroundColor: colors.primary,
                                    minimumSize: const Size(0, 42),
                                  ),
                                  onPressed: () => ref
                                      .read(navTabIndexProvider.notifier)
                                      .setTab(2),
                                  child: const Text("Ijodni boshlash"),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.edit_note_rounded,
                            size: 62,
                            color: colors.onPrimary.withValues(alpha: 0.25),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedBannerCard extends StatelessWidget {
  const _FeaturedBannerCard({
    required this.work,
    required this.onTap,
  });

  final Work work;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradientColors = AppConstants.gradientForKey(work.coverUrl, work.id);

    return Material(
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Tavsiya · ${work.category}',
                          style: const TextStyle(
                            color: Color(0xFFFFF8E8),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            work.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'serif',
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            work.authorName,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            work.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                BookCover(
                  title: work.title,
                  authorName: work.authorName,
                  coverUrl: work.coverUrl,
                  seed: work.id,
                  width: 96,
                  height: 144,
                  borderRadius: 12,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 108,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: colors.primary, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
