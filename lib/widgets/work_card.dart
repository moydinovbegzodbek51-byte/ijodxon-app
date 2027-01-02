import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/work.dart';
import 'book_cover.dart';
import 'official_badge.dart';

/// Gorizontal ro'yxatlar uchun 2:3 nisbatdagi nafis kitob kartochkasi.
class WorkPosterCard extends StatelessWidget {
  const WorkPosterCard({
    super.key,
    required this.work,
    required this.onTap,
    this.width = 138,
  });

  final Work work;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(
              title: work.title,
              authorName: work.authorName,
              coverUrl: work.coverUrl,
              seed: work.id,
              width: width,
              height: width * 1.5, // 2:3 nisbat
              compact: true,
              isOfficial: work.isOfficial,
            ),
            const SizedBox(height: 9),
            Text(
              work.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.serifStyle(
                color: colors.onSurface,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              work.authorName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 12.5,
                  color: colors.secondary,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    AppUtils.formatCount(work.likesCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.schedule_rounded,
                  size: 12,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 3),
                Text(
                  '${work.readingTimeMinutes} daq',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Qidiruv, Profil va Muallif sahifalari uchun ro'yxat kartochkasi.
class WorkListTileCard extends StatelessWidget {
  const WorkListTileCard({
    super.key,
    required this.work,
    required this.onTap,
    this.trailing,
    this.showStatusBadge = false,
  });

  final Work work;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showStatusBadge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(
                title: work.title,
                authorName: work.authorName,
                coverUrl: work.coverUrl,
                seed: work.id,
                width: 68,
                height: 102, // 2:3 nisbat
                borderRadius: 10,
                showText: false,
                isOfficial: work.isOfficial,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        WorkOriginBadge(
                          isOfficial: work.isOfficial,
                          compact: true,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            work.category,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (showStatusBadge)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: work.isPublished
                                  ? Colors.green.withValues(alpha: 0.14)
                                  : colors.secondary.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              work.statusLabel,
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                color: work.isPublished
                                    ? Colors.green.shade700
                                    : colors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      work.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.serifStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      work.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.5,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '~${work.readingTimeMinutes} daq',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.favorite_rounded,
                          size: 13.5,
                          color: colors.secondary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          AppUtils.formatCount(work.likesCount),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.visibility_outlined,
                          size: 13.5,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            AppUtils.formatCount(work.viewsCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
