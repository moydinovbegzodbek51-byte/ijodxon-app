import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../widgets/auth_prompt_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/work_card.dart';
import 'auth_screen.dart';
import 'work_detail_screen.dart';
import 'work_editor_screen.dart';

/// Ijod (Nashr etish) bo'limi — muallif studiyasi.
class PublishScreen extends ConsumerWidget {
  const PublishScreen({super.key});

  Future<void> _openCreateEditor(BuildContext context, WidgetRef ref) async {
    final isAuth = ref.read(authProvider).isAuthenticated;
    final allowed = await ensureAuthenticated(
      context,
      isAuthenticated: isAuth,
      reason: "O'z asaringizni yozish va nashr etish uchun hisobingizga kiring.",
    );
    if (!allowed || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WorkEditorScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final myWorks = ref.watch(userLibraryProvider).myWorks;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ijod')),
        body: EmptyStateView(
          icon: Icons.edit_note_rounded,
          title: "O'z asaringizni dunyoga taniting",
          subtitle:
              "Kitob, she'rlar to'plami yoki hikoyangizni yozib, bepul nashr etish uchun hisobingizga kiring.",
          actionLabel: 'Kirish yoki ro‘yxatdan o‘tish',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AuthScreen(allowGuestSkip: false),
            ),
          ),
        ),
      );
    }

    final drafts = myWorks.where((w) => w.isDraft).toList();
    final published = myWorks.where((w) => w.isPublished).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ijod studiyasi'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateEditor(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yangi asar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Tezkor boshlash kartochkasi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary,
                  colors.primary.withValues(alpha: 0.78),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bugun nima yozamiz?",
                  style: textTheme.titleLarge?.copyWith(
                    color: colors.onPrimary,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Kitob, she'rlar to'plami yoki hikoya yarating. Avval qoralama sifatida saqlab, tayyor bo'lganda barchaga ulashishingiz mumkin.",
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.primary,
                    minimumSize: const Size(0, 42),
                  ),
                  onPressed: () => _openCreateEditor(context, ref),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Asar yaratish'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          if (myWorks.isEmpty)
            EmptyStateView(
              icon: Icons.auto_stories_outlined,
              title: "Hali asaringiz yo'q",
              subtitle:
                  "Birinchi kitob, she'r yoki hikoyangizni yaratish uchun «Yangi asar» tugmasini bosing.",
              actionLabel: 'Boshlash',
              onAction: () => _openCreateEditor(context, ref),
            )
          else ...[
            if (drafts.isNotEmpty) ...[
              Text(
                'Qoralamalar (${drafts.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...drafts.map(
                (work) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkListTileCard(
                    work: work,
                    showStatusBadge: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkEditorScreen(existingWork: work),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Tahrirlash',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkEditorScreen(existingWork: work),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (published.isNotEmpty) ...[
              Text(
                'Nashr etilganlar (${published.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...published.map(
                (work) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkListTileCard(
                    work: work,
                    showStatusBadge: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkDetailScreen(
                          workId: work.id,
                          fallbackWork: work,
                        ),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Tahrirlash',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkEditorScreen(existingWork: work),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
