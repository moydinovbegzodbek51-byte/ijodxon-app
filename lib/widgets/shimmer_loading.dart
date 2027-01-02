import 'package:material_ui/material_ui.dart';

/// Yuklanish jarayonida ko'rsatiladigan sokin shimmer skelet effekti.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 14,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF202724) : const Color(0xFFECE6DC);
    final highlight = isDark ? const Color(0xFF2E3834) : const Color(0xFFF7F3EC);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = -1.0 + 2.0 * _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, 0),
              end: Alignment(slide + 0.8, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

/// Bosh sahifa uchun shimmer skelet holati.
class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const ShimmerBox(height: 210, borderRadius: 22),
          const SizedBox(height: 24),
          const ShimmerBox(width: 150, height: 22, borderRadius: 8),
          const SizedBox(height: 12),
          SizedBox(
            height: 84,
            child: Row(
              children: const [
                Expanded(child: ShimmerBox(height: 84, borderRadius: 18)),
                SizedBox(width: 10),
                Expanded(child: ShimmerBox(height: 84, borderRadius: 18)),
                SizedBox(width: 10),
                Expanded(child: ShimmerBox(height: 84, borderRadius: 18)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const ShimmerBox(width: 180, height: 22, borderRadius: 8),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: Row(
              children: const [
                Expanded(child: ShimmerBox(height: 210, borderRadius: 14)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 210, borderRadius: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
