import 'package:material_ui/material_ui.dart';

/// Rasmiy kutubxona (oltin) va Ijodkorlar (zumrad) nishoni.
class WorkOriginBadge extends StatelessWidget {
  const WorkOriginBadge({
    super.key,
    required this.isOfficial,
    this.compact = false,
  });

  final bool isOfficial;
  final bool compact;

  static const Color gold = Color(0xFFC89B3C);
  static const Color goldDark = Color(0xFF9C721D);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isOfficial) {
      final fg = isDark ? const Color(0xFFF0CB73) : goldDark;
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 2.5 : 4,
        ),
        decoration: BoxDecoration(
          color: gold.withValues(alpha: isDark ? 0.22 : 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: gold.withValues(alpha: isDark ? 0.45 : 0.35),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_rounded,
              size: compact ? 11.5 : 13.5,
              color: fg,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                compact ? 'Rasmiy' : 'Ijodxon rasmiy',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: isDark ? 0.2 : 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.edit_rounded,
            size: compact ? 11 : 12.5,
            color: colors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            'Ijodkor',
            style: TextStyle(
              color: colors.primary,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
