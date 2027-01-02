import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Asar muqovasini ko'rsatuvchi widget (standart 2:3 kitob nisbatida).
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    required this.authorName,
    this.coverUrl,
    this.memoryBytes,
    this.seed = 'ijodxon',
    this.width,
    this.height,
    this.borderRadius = 14,
    this.showText = true,
    this.compact = false,
    this.isOfficial = false,
  });

  final String title;
  final String authorName;
  final String? coverUrl;
  final Uint8List? memoryBytes;
  final String seed;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showText;
  final bool compact;
  final bool isOfficial;

  bool get _isNetworkImage =>
      coverUrl != null &&
      (coverUrl!.startsWith('http://') || coverUrl!.startsWith('https://'));

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (memoryBytes != null) {
      content = Image.memory(
        memoryBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (_isNetworkImage) {
      content = Image.network(
        coverUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _buildGradientCover(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _buildGradientCover();
        },
      );
    } else {
      content = _buildGradientCover();
    }

    final resolvedHeight =
        height ?? (width != null ? width! * 1.5 : null); // 2:3 nisbat

    return Container(
      width: width,
      height: resolvedHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (isOfficial)
              Positioned(
                top: compact ? 6 : 8,
                right: compact ? 6 : 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    size: 13,
                    color: Color(0xFFE7C266),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientCover() {
    final colors = AppConstants.gradientForKey(coverUrl, seed);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Adabiy bezak chiziqlari
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: compact ? 62 : 92,
              height: compact ? 62 : 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: 8,
            top: 0,
            bottom: 0,
            child: Container(
              width: 1,
              color: const Color(0xFFC89B3C).withValues(alpha: 0.28),
            ),
          ),
          if (showText)
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 12 : 16,
                compact ? 12 : 18,
                compact ? 10 : 14,
                compact ? 10 : 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: compact ? 22 : 28,
                    height: 2,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC89B3C).withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: compact ? 3 : 4,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.serifStyle(
                          color: const Color(0xFFFFFBF2),
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 12.5 : 16,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: compact ? 9.5 : 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
