import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../core/utils.dart';
import '../models/profile.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/theme_selector_sheet.dart';
import '../widgets/work_card.dart';
import 'auth_screen.dart';
import 'reader_screen.dart';
import 'work_detail_screen.dart';
import 'work_editor_screen.dart';

/// Profil ekrani: avatar, ism, bio, statistika, 3 tab va sozlamalar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _openSettingsSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user;
    final settings = ref.read(readerSettingsProvider);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Sozlamalar',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                ),
              ),
              if (user != null)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Profilni tahrirlash'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _showEditProfileDialog(context, ref, user);
                  },
                ),
              ListTile(
                leading: Icon(settings.themeMode.icon),
                title: const Text('Mutolaa mavzusi'),
                subtitle: Text(settings.themeMode.label),
                onTap: () {
                  Navigator.of(ctx).pop();
                  showThemeSelectorSheet(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(AppConfig.appName),
                subtitle: Text(
                  ref.read(appRepositoryProvider).isDemoMode
                      ? 'Demo rejim (Supabase kalitlari hali kiritilmagan)'
                      : 'Supabase bulut bazasiga ulangan',
                ),
              ),
              if (user != null) ...[
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: Theme.of(ctx).colorScheme.error,
                  ),
                  title: Text(
                    'Hisobdan chiqish',
                    style: TextStyle(
                      color: Theme.of(ctx).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await ref.read(authProvider.notifier).signOut();
                    if (context.mounted) {
                      AppUtils.showMessage(context, 'Hisobdan chiqdingiz');
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) async {
    final fullNameController = TextEditingController(text: user.fullName);
    final usernameController = TextEditingController(text: user.username);
    final bioController = TextEditingController(text: user.bio);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profilni tahrirlash'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fullNameController,
                decoration: const InputDecoration(labelText: 'Ism va familiya'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Foydalanuvchi nomi'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "O'zingiz haqingizda"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      try {
        await ref.read(authProvider.notifier).updateProfile(
              fullName: fullNameController.text,
              username: usernameController.text,
              bio: bioController.text,
            );
        if (context.mounted) {
          AppUtils.showMessage(context, 'Profil yangilandi');
        }
      } catch (e) {
        if (context.mounted) {
          AppUtils.showMessage(context, AppUtils.friendlyError(e), isError: true);
        }
      }
    }

    fullNameController.dispose();
    usernameController.dispose();
    bioController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final worksState = ref.watch(worksProvider);
    final libraryState = ref.watch(userLibraryProvider);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final publishedMyWorksCount =
        libraryState.myWorks.where((w) => w.isPublished).length;
    final bookmarkedWorks = worksState.items
        .where((w) => libraryState.bookmarkIds.contains(w.id))
        .toList();
    final historyWorks = <(Work, String, double)>[];
    for (final p in libraryState.readingProgress) {
      final w = worksState.findById(p.workId);
      if (w != null) {
        historyWorks.add((w, p.chapterId, p.scrollPosition));
      }
    }

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profil'),
          actions: [
            IconButton(
              tooltip: 'Sozlamalar',
              onPressed: () => _openSettingsSheet(context, ref),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            EmptyStateView(
              icon: Icons.person_outline_rounded,
              title: "Mehmon rejimidasiz",
              subtitle:
                  "Asarlarni saqlash, yoqtirish, izoh qoldirish va o'z ijodingizni nashr etish uchun hisobingizga kiring.",
              actionLabel: "Kirish yoki ro'yxatdan o'tish",
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AuthScreen(allowGuestSkip: false),
                ),
              ),
            ),
            if (historyWorks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                "O'qish tarixi",
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...historyWorks.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkListTileCard(
                    work: entry.$1,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(
                          work: entry.$1,
                          initialChapterId: entry.$2,
                          initialScrollOffset: entry.$3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profil'),
          actions: [
            IconButton(
              tooltip: 'Sozlamalar',
              onPressed: () => _openSettingsSheet(context, ref),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor:
                                  colors.primary.withValues(alpha: 0.14),
                              backgroundImage: user.avatarUrl != null
                                  ? NetworkImage(user.avatarUrl!)
                                  : null,
                              child: user.avatarUrl == null
                                  ? Text(
                                      AppUtils.initialsFromName(user.displayName),
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: colors.primary,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '@${user.username}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (user.bio.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      user.bio,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ProfileStat(
                              value: '$publishedMyWorksCount',
                              label: 'Nashr etilgan\nasarlar',
                            ),
                            _ProfileStat(
                              value: '${libraryState.bookmarkIds.length}',
                              label: 'Saqlanganlar',
                            ),
                            _ProfileStat(
                              value: '${libraryState.likedWorkIds.length}',
                              label: 'Yoqtirishlar',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _ProfileTabBarDelegate(
                TabBar(
                  indicatorColor: colors.primary,
                  labelColor: colors.primary,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  labelStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: const [
                    Tab(text: 'Mening ijodlarim'),
                    Tab(text: 'Saqlanganlar'),
                    Tab(text: "O'qish tarixi"),
                  ],
                ),
                Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ],
          body: TabBarView(
            children: [
              // Mening ijodlarim
              libraryState.myWorks.isEmpty
                  ? EmptyStateView(
                      icon: Icons.edit_note_rounded,
                      title: "Hali asaringiz yo'q",
                      subtitle: "Ilhom kelganda birinchi asaringizni yozib ko'ring!",
                      actionLabel: "Asar yaratish",
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const WorkEditorScreen(),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: libraryState.myWorks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final work = libraryState.myWorks[index];
                        return WorkListTileCard(
                          work: work,
                          showStatusBadge: true,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => work.isDraft
                                  ? WorkEditorScreen(existingWork: work)
                                  : WorkDetailScreen(
                                      workId: work.id,
                                      fallbackWork: work,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),

              // Saqlanganlar
              bookmarkedWorks.isEmpty
                  ? EmptyStateView(
                      icon: Icons.bookmark_border_rounded,
                      title: "Saqlangan asarlar yo'q",
                      subtitle:
                          "Yoqqan kitob va hikoyalaringizni saqlab qo'ying — ular shu yerda ko'rinadi.",
                      actionLabel: "Asarlarni ko'rish",
                      onAction: () =>
                          ref.read(navTabIndexProvider.notifier).setTab(0),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: bookmarkedWorks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final work = bookmarkedWorks[index];
                        return WorkListTileCard(
                          work: work,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WorkDetailScreen(workId: work.id),
                            ),
                          ),
                        );
                      },
                    ),

              // O'qish tarixi
              historyWorks.isEmpty
                  ? EmptyStateView(
                      icon: Icons.history_rounded,
                      title: "O'qish tarixi bo'sh",
                      subtitle:
                          "Biror asarni o'qishni boshlaganingizda, to'xtagan joyingiz avtomatik saqlanadi.",
                      actionLabel: "Mutolaani boshlash",
                      onAction: () =>
                          ref.read(navTabIndexProvider.notifier).setTab(0),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: historyWorks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final entry = historyWorks[index];
                        return WorkListTileCard(
                          work: entry.$1,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                work: entry.$1,
                                initialChapterId: entry.$2,
                                initialScrollOffset: entry.$3,
                              ),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Davom ettirish',
                            icon: Icon(
                              Icons.play_circle_outline_rounded,
                              color: colors.primary,
                            ),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  work: entry.$1,
                                  initialChapterId: entry.$2,
                                  initialScrollOffset: entry.$3,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.2),
        ),
      ],
    );
  }
}

class _ProfileTabBarDelegate extends SliverPersistentHeaderDelegate {
  _ProfileTabBarDelegate(this.tabBar, this.backgroundColor);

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
  bool shouldRebuild(covariant _ProfileTabBarDelegate oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor;
  }
}
