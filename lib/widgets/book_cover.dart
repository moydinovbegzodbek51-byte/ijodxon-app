import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Asar muqovasini ko'rsatuvchi widget.
/// Haqiqiy rasm URL, tanlangan lokal baytlar yoki badiiy gradient muqovani chizadi.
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

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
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
              width: compact ? 64 : 92,
              height: compact ? 64 : 92,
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
              color: Colors.white.withValues(alpha: 0.14),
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
                      color: const Color(0xFFE6BE7A).withValues(alpha: 0.9),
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
                        style: TextStyle(
                          color: const Color(0xFFFFFBF2),
                          fontFamily: 'serif',
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 13 : 17,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: compact ? 10 : 11.5,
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
