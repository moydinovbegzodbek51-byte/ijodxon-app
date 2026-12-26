import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils.dart';
import '../models/profile.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/work_card.dart';
import 'work_detail_screen.dart';

/// Muallifning ommaviy profili va uning nashr etilgan asarlari.
class AuthorProfileScreen extends ConsumerWidget {
  const AuthorProfileScreen({
    super.key,
    required this.authorId,
    this.initialProfile,
  });

  final String authorId;
  final UserProfile? initialProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(authorProfileProvider(authorId));
    final profile = profileAsync.value ?? initialProfile;
    final works = ref
        .watch(worksProvider)
        .items
        .where((w) => w.authorId == authorId)
        .toList();

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalLikes = works.fold<int>(0, (sum, w) => sum + w.likesCount);
    final totalViews = works.fold<int>(0, (sum, w) => sum + w.viewsCount);

    return Scaffold(
      appBar: AppBar(title: const Text('Muallif profili')),
      body: profile == null && profileAsync.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                // Profil kartochkasi
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: colors.primary.withValues(alpha: 0.14),
                          backgroundImage: profile?.avatarUrl != null
                              ? NetworkImage(profile!.avatarUrl!)
                              : null,
                          child: profile?.avatarUrl == null
                              ? Text(
                                  AppUtils.initialsFromName(
                                    profile?.displayName ?? 'M',
                                  ),
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: colors.primary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          profile?.displayName ?? "Noma'lum muallif",
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${profile?.username ?? 'ijodkor'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if ((profile?.bio ?? '').isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            profile!.bio,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                        ],
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _StatBadge(
                              label: 'Asarlar',
                              value: '${works.length}',
                            ),
                            _StatBadge(
                              label: 'Yoqtirishlar',
                              value: AppUtils.formatCount(totalLikes),
                            ),
                            _StatBadge(
                              label: "O'qishlar",
                              value: AppUtils.formatCount(totalViews),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Nashr etilgan asarlari",
                  style: textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 12),
                if (works.isEmpty)
                  const EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: "Hozircha asarlar yo'q",
                    subtitle: "Bu muallif hali ommaviy asar nashr etmagan.",
                  )
                else
                  ...works.map(
                    (work) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: WorkListTileCard(
                        work: work,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => WorkDetailScreen(workId: work.id),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}
