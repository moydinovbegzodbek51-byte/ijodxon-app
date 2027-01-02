import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../models/chapter.dart';
import '../models/reading_progress.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';
import '../services/app_repository.dart';

/// Chalg'itmaydigan, qulay mutolaa ekrani:
/// Lora serif shrifti, markazga bosganda boshqaruv panellarini yashirish/ko'rsatish,
/// A- / A+ shrift o'lchami, Yorug'/Sepia/Tungi doira tugmalari, o'qish % ko'rsatkichi.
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
  double _lastScrollOffset = 0;
  Timer? _saveDebounce;

  late final AppRepository _repository;
  String? _userId;

  List<Chapter> get _chapters => widget.work.chapters;
  Chapter get _currentChapter => _chapters[_chapterIndex];

  @override
  void initState() {
    super.initState();
    _repository = ref.read(appRepositoryProvider);
    _userId = ref.read(authProvider).user?.id;

    _chapterIndex = 0;
    if (widget.initialChapterId != null) {
      final found = _chapters.indexWhere((c) => c.id == widget.initialChapterId);
      if (found >= 0) _chapterIndex = found;
    }

    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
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
    if (_chapters.isNotEmpty) {
      final progress = ReadingProgress(
        userId: _userId ?? 'guest',
        workId: widget.work.id,
        chapterId: _currentChapter.id,
        scrollPosition: _lastScrollOffset,
        updatedAt: DateTime.now(),
      );
      _repository.saveReadingProgress(progress, isGuest: _userId == null);
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final offset = _scrollController.offset;
    _lastScrollOffset = offset;
    final ratio = max <= 0 ? 1.0 : (offset / max).clamp(0.0, 1.0);
    if ((ratio - _scrollRatio).abs() > 0.01) {
      setState(() => _scrollRatio = ratio);
    }

    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 700), _persistProgress);
  }

  void _persistProgress() {
    if (!mounted || _chapters.isEmpty) return;
    final offset = _scrollController.hasClients ? _scrollController.offset : 0.0;
    _lastScrollOffset = offset;
    ref.read(userLibraryProvider.notifier).saveProgress(
          workId: widget.work.id,
          chapterId: _currentChapter.id,
          scrollPosition: offset,
        );
  }

  void _goToChapter(int newIndex) {
    if (newIndex < 0 || newIndex >= _chapters.length) return;
    HapticFeedback.selectionClick();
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
    final settingsNotifier = ref.read(readerSettingsProvider.notifier);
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
                      style: AppTheme.serifStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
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
                        style: AppTheme.serifStyle(
                          color: colors.onSurface,
                          fontSize: 14,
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
          // Asosiy mutolaa matni (markazga bosilganda barlar yashiriladi/ochiladi)
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => setState(() => _showChrome = !_showChrome),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(24, 96, 24, 150),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_chapterIndex + 1}-bob / ${_chapters.length}  ·  ${widget.work.authorName}',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentChapter.title,
                        style: AppTheme.serifStyle(
                          color: textColor,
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
                                ? 'Audio pleyer keyingi yangilanishda ulanadi.'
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
                            style: AppTheme.serifStyle(
                              color: textColor,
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

          // Yuqori boshqaruv paneli + o'qish foiz chizig'i
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            top: _showChrome ? 0 : -120,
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
                                style: AppTheme.serifStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${_currentChapter.title} · ${(_scrollRatio * 100).round()}%',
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
                          icon: Icon(Icons.tune_rounded, color: textColor),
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
                      minHeight: 2.5,
                      backgroundColor: textColor.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Pastki panel: A- / A+, Yorug'/Sepia/Tungi doiralar, Oldingi/Keyingi bob
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            bottom: _showChrome ? 0 : -150,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: bgColor.withValues(alpha: 0.97),
                border: Border(
                  top: BorderSide(color: textColor.withValues(alpha: 0.10)),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // A- / A+ shrift boshqaruvi
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _FontStepButton(
                              label: 'A-',
                              textColor: textColor,
                              onTap: settings.fontSize > 14
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      settingsNotifier
                                          .setFontSize(settings.fontSize - 1);
                                    }
                                  : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '${settings.fontSize.round()}',
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _FontStepButton(
                              label: 'A+',
                              textColor: textColor,
                              onTap: settings.fontSize < 28
                                  ? () {
                                      HapticFeedback.selectionClick();
                                      settingsNotifier
                                          .setFontSize(settings.fontSize + 1);
                                    }
                                  : null,
                            ),
                          ],
                        ),

                        // Yorug' / Sepia / Tungi rangli doiralar
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: ReadingThemeMode.values.map((mode) {
                            final selected = settings.themeMode == mode;
                            final dotBg = switch (mode) {
                              ReadingThemeMode.light => AppTheme.lightBg,
                              ReadingThemeMode.sepia => AppTheme.sepiaBg,
                              ReadingThemeMode.dark => AppTheme.darkBg,
                            };
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Tooltip(
                                message: mode.label,
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    settingsNotifier.setThemeMode(mode);
                                  },
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: dotBg,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? colors.primary
                                            : textColor.withValues(alpha: 0.28),
                                        width: selected ? 2.5 : 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: hasPrev
                              ? () => _goToChapter(_chapterIndex - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded, size: 20),
                          label: const Text('Oldingi'),
                        ),
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '${_chapterIndex + 1}/${_chapters.length} · ${(_scrollRatio * 100).round()}%',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: hasNext
                              ? () => _goToChapter(_chapterIndex + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded, size: 20),
                          label: const Text('Keyingi'),
                        ),
                      ],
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

class _FontStepButton extends StatelessWidget {
  const _FontStepButton({
    required this.label,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: textColor.withValues(alpha: onTap == null ? 0.03 : 0.08),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              color: onTap == null
                  ? textColor.withValues(alpha: 0.35)
                  : textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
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
              'Mutolaa sozlamalari',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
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
