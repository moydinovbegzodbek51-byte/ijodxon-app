import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/chapter.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';

/// Chalg'itmaydigan, qulay mutolaa ekrani.
/// Shrift o'lchami, qator orasi, Yorug'/Sepia/Tungi rejimlar,
/// oxirgi o'qilgan bob va scroll pozitsiyasini avtomatik saqlash.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.work,
    this.initialChapterId,
    this.initialScrollOffset = 0,
  });

  final Work work;
  final String? initialChapterId;
  final double initialScrollOffset;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  late int _chapterIndex;
  bool _showChrome = true;
  double _scrollRatio = 0;
  Timer? _saveDebounce;

  List<Chapter> get _chapters => widget.work.chapters;
  Chapter get _currentChapter => _chapters[_chapterIndex];

  @override
  void initState() {
    super.initState();
    _chapterIndex = 0;
    if (widget.initialChapterId != null) {
      final found = _chapters.indexWhere((c) => c.id == widget.initialChapterId);
      if (found >= 0) _chapterIndex = found;
    }

    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialScrollOffset > 0 && _scrollController.hasClients) {
        final max = _scrollController.position.maxScrollExtent;
        _scrollController.jumpTo(widget.initialScrollOffset.clamp(0, max));
      }
      _persistProgress();
    });
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _persistProgress();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final offset = _scrollController.offset;
    final ratio = max <= 0 ? 1.0 : (offset / max).clamp(0.0, 1.0);
    if ((ratio - _scrollRatio).abs() > 0.01) {
      setState(() => _scrollRatio = ratio);
    }

    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 700), _persistProgress);
  }

  void _persistProgress() {
    if (_chapters.isEmpty) return;
    final offset = _scrollController.hasClients ? _scrollController.offset : 0.0;
    ref.read(userLibraryProvider.notifier).saveProgress(
          workId: widget.work.id,
          chapterId: _currentChapter.id,
          scrollPosition: offset,
        );
  }

  void _goToChapter(int newIndex) {
    if (newIndex < 0 || newIndex >= _chapters.length) return;
    setState(() {
      _chapterIndex = newIndex;
      _scrollRatio = 0;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _persistProgress();
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ReaderSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(readerSettingsProvider);
    final colors = Theme.of(context).colorScheme;

    final bgColor = switch (settings.themeMode) {
      ReadingThemeMode.light => AppTheme.lightBg,
      ReadingThemeMode.sepia => AppTheme.sepiaBg,
      ReadingThemeMode.dark => AppTheme.darkBg,
    };
    final textColor = switch (settings.themeMode) {
      ReadingThemeMode.light => AppTheme.lightText,
      ReadingThemeMode.sepia => AppTheme.sepiaText,
      ReadingThemeMode.dark => AppTheme.darkText,
    };
    final mutedColor = switch (settings.themeMode) {
      ReadingThemeMode.light => AppTheme.lightMuted,
      ReadingThemeMode.sepia => AppTheme.sepiaMuted,
      ReadingThemeMode.dark => AppTheme.darkMuted,
    };

    final hasPrev = _chapterIndex > 0;
    final hasNext = _chapterIndex < _chapters.length - 1;
    final paragraphs = _currentChapter.content
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
      endDrawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mundarija',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.work.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _chapters.length,
                  itemBuilder: (context, index) {
                    final ch = _chapters[index];
                    final selected = index == _chapterIndex;
                    return ListTile(
                      selected: selected,
                      leading: CircleAvatar(
                        radius: 15,
                        backgroundColor: selected
                            ? colors.primary
                            : colors.surfaceContainerHighest,
                        foregroundColor:
                            selected ? colors.onPrimary : colors.onSurface,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        ch.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      trailing: ch.hasAudio
                          ? const Icon(Icons.headphones_rounded, size: 18)
                          : null,
                      onTap: () {
                        Navigator.of(context).pop();
                        _goToChapter(index);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Asosiy mutolaa matni
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => setState(() => _showChrome = !_showChrome),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(24, 92, 24, 120),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_chapterIndex + 1}-bob / ${_chapters.length}',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentChapter.title,
                        style: TextStyle(
                          color: textColor,
                          fontFamily: 'serif',
                          fontSize: settings.fontSize + 6,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Kelajakda audio pleyer ulash uchun nuqta (audio_url)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          AppUtils.showMessage(
                            context,
                            _currentChapter.hasAudio
                                ? "Audio pleyer keyingi yangilanishda ulanadi."
                                : "Audio versiya tez orada qo'shiladi.",
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: textColor.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.headphones_rounded,
                                size: 16,
                                color: mutedColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _currentChapter.hasAudio
                                    ? 'Audio mavjud'
                                    : 'Audio versiya tez orada',
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...paragraphs.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            p,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: 'serif',
                              fontSize: settings.fontSize,
                              height: settings.lineHeight,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Divider(color: textColor.withValues(alpha: 0.14)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: hasPrev
                                  ? () => _goToChapter(_chapterIndex - 1)
                                  : null,
                              icon: const Icon(Icons.arrow_back_rounded),
                              label: const Text('Oldingi bob'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: hasNext
                                  ? () => _goToChapter(_chapterIndex + 1)
                                  : () {
                                      AppUtils.showMessage(
                                        context,
                                        "Tabriklaymiz! Asarni oxirigacha o'qib chiqdingiz.",
                                      );
                                    },
                              icon: Icon(
                                hasNext
                                    ? Icons.arrow_forward_rounded
                                    : Icons.check_circle_outline_rounded,
                              ),
                              label: Text(hasNext ? 'Keyingi bob' : 'Tugadi'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Yuqori boshqaruv paneli
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            top: _showChrome ? 0 : -110,
            left: 0,
            right: 0,
            child: Container(
              color: bgColor.withValues(alpha: 0.96),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Orqaga',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.arrow_back_rounded, color: textColor),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.work.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                _currentChapter.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: "O'qish sozlamalari",
                          onPressed: _showSettingsSheet,
                          icon: Icon(Icons.text_fields_rounded, color: textColor),
                        ),
                        IconButton(
                          tooltip: 'Mundarija',
                          onPressed: () =>
                              _scaffoldKey.currentState?.openEndDrawer(),
                          icon: Icon(Icons.list_rounded, color: textColor),
                        ),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: _scrollRatio,
                      minHeight: 2,
                      backgroundColor: textColor.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Pastki ixcham navigatsiya paneli
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            bottom: _showChrome ? 0 : -110,
            left: 0,
            right: 0,
            child: Container(
              color: bgColor.withValues(alpha: 0.96),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed:
                          hasPrev ? () => _goToChapter(_chapterIndex - 1) : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: const Text('Oldingi'),
                    ),
                    Text(
                      '${_chapterIndex + 1} / ${_chapters.length} · ${(_scrollRatio * 100).round()}%',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed:
                          hasNext ? () => _goToChapter(_chapterIndex + 1) : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                      label: const Text('Keyingi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderSettingsSheet extends ConsumerWidget {
  const _ReaderSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider);
    final notifier = ref.read(readerSettingsProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Mutolaa sozlamalari",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Rejim tanlash
            Text(
              'Rang rejimi',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: ReadingThemeMode.values.map((mode) {
                final selected = settings.themeMode == mode;
                final previewBg = switch (mode) {
                  ReadingThemeMode.light => AppTheme.lightBg,
                  ReadingThemeMode.sepia => AppTheme.sepiaBg,
                  ReadingThemeMode.dark => AppTheme.darkBg,
                };
                final previewFg = switch (mode) {
                  ReadingThemeMode.light => AppTheme.lightText,
                  ReadingThemeMode.sepia => AppTheme.sepiaText,
                  ReadingThemeMode.dark => AppTheme.darkText,
                };
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => notifier.setThemeMode(mode),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: previewBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? colors.primary
                                : colors.outlineVariant,
                            width: selected ? 2.2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(mode.icon, size: 17, color: previewFg),
                            const SizedBox(width: 6),
                            Text(
                              mode.label,
                              style: TextStyle(
                                color: previewFg,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Shrift o'lchami
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Shrift o'lchami",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${settings.fontSize.round()} px',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Slider(
              value: settings.fontSize,
              min: 14,
              max: 28,
              divisions: 14,
              onChanged: notifier.setFontSize,
            ),

            // Qator oralig'i
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Qator oralig'i",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  settings.lineHeight.toStringAsFixed(2),
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Slider(
              value: settings.lineHeight,
              min: 1.25,
              max: 2.2,
              divisions: 19,
              onChanged: notifier.setLineHeight,
            ),
          ],
        ),
      ),
    );
  }
}
