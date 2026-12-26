import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../models/work.dart';
import '../providers/app_providers.dart';
import '../services/app_repository.dart';
import '../widgets/book_cover.dart';
import 'chapter_editor_screen.dart';

/// Asar yaratish va tahrirlash ekrani:
/// Muqova yuklash yoki gradient tanlash, kategoriya, teglar, tur,
/// ko'p bobli muharrir (qo'shish, tahrirlash, tartiblash), Qoralama / Nashr etish.
class WorkEditorScreen extends ConsumerStatefulWidget {
  const WorkEditorScreen({
    super.key,
    this.existingWork,
  });

  final Work? existingWork;

  @override
  ConsumerState<WorkEditorScreen> createState() => _WorkEditorScreenState();
}

class _WorkEditorScreenState extends ConsumerState<WorkEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _tagsController;

  late String _category;
  late String _contentType;
  String? _coverUrl;
  Uint8List? _coverBytes;
  String _coverExt = 'jpg';
  int _selectedGradient = 0;
  late List<ChapterDraftInput> _chapters;
  bool _saving = false;

  bool get _isEditing => widget.existingWork != null;

  @override
  void initState() {
    super.initState();
    final w = widget.existingWork;
    _titleController = TextEditingController(text: w?.title ?? '');
    _descriptionController = TextEditingController(text: w?.description ?? '');
    _tagsController = TextEditingController(text: w?.tags.join(', ') ?? '');
    _category = w?.category ?? AppConstants.categories.first;
    _contentType = w?.contentType ?? AppConstants.contentTypes.first;
    _coverUrl = w?.coverUrl;
    if (_coverUrl != null && _coverUrl!.startsWith('gradient:')) {
      _selectedGradient =
          int.tryParse(_coverUrl!.replaceFirst('gradient:', '')) ?? 0;
    }
    _chapters = w?.chapters
            .map(
              (c) => ChapterDraftInput(
                id: c.id,
                title: c.title,
                content: c.content,
                audioUrl: c.audioUrl,
              ),
            )
            .toList() ??
        [];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final name = picked.name;
      final ext = name.contains('.') ? name.split('.').last.toLowerCase() : 'jpg';
      setState(() {
        _coverBytes = bytes;
        _coverExt = ext;
      });
    } catch (_) {
      if (mounted) {
        AppUtils.showMessage(
          context,
          "Rasm tanlashda xatolik yuz berdi. Gradient muqovadan foydalanishingiz mumkin.",
          isError: true,
        );
      }
    }
  }

  Future<void> _addOrEditChapter({int? index}) async {
    final result = await Navigator.of(context).push<ChapterDraftInput>(
      MaterialPageRoute(
        builder: (_) => ChapterEditorScreen(
          initialChapter: index != null ? _chapters[index] : null,
          chapterNumber: index != null ? index + 1 : _chapters.length + 1,
        ),
      ),
    );
    if (result == null) return;
    setState(() {
      if (index != null) {
        _chapters[index] = result;
      } else {
        _chapters.add(result);
      }
    });
  }

  Future<void> _save({required String status}) async {
    if (!_formKey.currentState!.validate()) return;

    if (status == 'published' && _chapters.isEmpty) {
      AppUtils.showMessage(
        context,
        "Nashr etishdan oldin kamida bitta bob yoki she'r qo'shing.",
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final effectiveCoverUrl = _coverBytes != null
          ? _coverUrl
          : (_coverUrl != null && _coverUrl!.startsWith('http')
              ? _coverUrl
              : 'gradient:$_selectedGradient');

      final input = WorkDraftInput(
        id: widget.existingWork?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        coverUrl: effectiveCoverUrl,
        coverBytes: _coverBytes,
        coverExtension: _coverExt,
        category: _category,
        contentType: _contentType,
        tags: AppUtils.parseTags(_tagsController.text),
        status: status,
        chapters: _chapters,
      );

      final saved = await ref.read(userLibraryProvider.notifier).saveWork(input);
      if (!mounted) return;
      AppUtils.showMessage(
        context,
        status == 'published'
            ? "Asaringiz muvaffaqiyatli nashr etildi!"
            : "Qoralama saqlandi!",
      );
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (mounted) {
        AppUtils.showMessage(context, AppUtils.friendlyError(e), isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final work = widget.existingWork;
    if (work == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Asarni o'chirish"),
        content: Text(
          '"${work.title}" asarini va uning barcha boblarini o\'chirishga ishonchingiz komilmi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(userLibraryProvider.notifier).deleteWork(work.id);
    if (mounted) {
      AppUtils.showMessage(context, "Asar o'chirildi");
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authorName = ref.watch(authProvider).user?.displayName ?? 'Muallif';
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Asarni tahrirlash' : 'Yangi asar yaratish'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: "O'chirish",
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
              onPressed: _saving ? null : _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            // Muqova preview va tanlash
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(
                  title: _titleController.text.trim().isEmpty
                      ? 'Asar nomi'
                      : _titleController.text.trim(),
                  authorName: authorName,
                  coverUrl: _coverBytes != null
                      ? null
                      : (_coverUrl != null && _coverUrl!.startsWith('http')
                          ? _coverUrl
                          : 'gradient:$_selectedGradient'),
                  memoryBytes: _coverBytes,
                  width: 112,
                  height: 160,
                  borderRadius: 14,
                  compact: true,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Muqova', style: textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        "Galereyadan rasm yuklang yoki tayyor rangli muqovani tanlang.",
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: _pickCoverImage,
                            icon: const Icon(Icons.image_outlined, size: 18),
                            label: const Text('Rasm yuklash'),
                          ),
                          if (_coverBytes != null ||
                              (_coverUrl != null &&
                                  _coverUrl!.startsWith('http')))
                            TextButton(
                              onPressed: () => setState(() {
                                _coverBytes = null;
                                _coverUrl = 'gradient:$_selectedGradient';
                              }),
                              child: const Text('Tozalash'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          AppConstants.coverGradients.length,
                          (i) {
                            final selected =
                                _coverBytes == null && _selectedGradient == i;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _coverBytes = null;
                                _coverUrl = 'gradient:$i';
                                _selectedGradient = i;
                              }),
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: AppConstants.coverGradients[i],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected
                                        ? colors.primary
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: selected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Asar turi
            Text('Asar turi', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: AppConstants.contentTypes
                  .map(
                    (type) => ButtonSegment<String>(
                      value: type,
                      label: Text(type),
                    ),
                  )
                  .toList(),
              selected: {_contentType},
              onSelectionChanged: (values) =>
                  setState(() => _contentType = values.first),
            ),
            const SizedBox(height: 6),
            Text(
              AppConstants.contentTypeDescription(_contentType),
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 18),

            // Sarlavha
            TextFormField(
              controller: _titleController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Asar sarlavhasi',
                hintText: "Masalan: Tonggi orzular",
              ),
              validator: (value) {
                if (value == null || value.trim().length < 2) {
                  return "Iltimos, asar sarlavhasini kiriting";
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Tavsif
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Qisqa tavsif',
                hintText: "Asaringiz nima haqida? Kitobxonlarni qiziqtiradigan qisqa izoh yozing...",
              ),
              validator: (value) {
                if (value == null || value.trim().length < 10) {
                  return "Kamida 10 ta belgidan iborat tavsif yozing";
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Kategoriya
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Kategoriya',
              ),
              items: AppConstants.categories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 14),

            // Teglar
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Teglar (vergul bilan ajrating)',
                hintText: "hikoya, samarqand, ilhom, muhabbat",
                prefixIcon: Icon(Icons.tag_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // Boblar bo'limi
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Boblar (${_chapters.length})',
                        style: textTheme.titleLarge?.copyWith(fontSize: 18),
                      ),
                      Text(
                        "Tartibini o'zgartirish uchun boblarni sudrang",
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _addOrEditChapter(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text("Bob qo'shish"),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_chapters.isEmpty)
              Card(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.post_add_rounded,
                        size: 36,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Hali boblar qo'shilmagan",
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Birinchi bob yoki she'ringizni qo'shish uchun yuqoridagi tugmani bosing.",
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _chapters.length,
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    final item = _chapters.removeAt(oldIndex);
                    _chapters.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final ch = _chapters[index];
                  return Card(
                    key: ValueKey('chapter-${ch.id ?? ch.title}-$index'),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primary.withValues(alpha: 0.14),
                        foregroundColor: colors.primary,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        ch.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        "${AppUtils.countWords(ch.content)} ta so'z",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Tahrirlash',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _addOrEditChapter(index: index),
                          ),
                          IconButton(
                            tooltip: "O'chirish",
                            icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            onPressed: () =>
                                setState(() => _chapters.removeAt(index)),
                          ),
                          const Icon(Icons.drag_handle_rounded),
                        ],
                      ),
                      onTap: () => _addOrEditChapter(index: index),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => _save(status: 'draft'),
                  child: const Text('Qoralama'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : () => _save(status: 'published'),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Nashr etish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
