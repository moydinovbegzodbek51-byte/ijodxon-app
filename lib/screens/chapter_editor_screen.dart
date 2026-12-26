import 'package:material_ui/material_ui.dart';

import '../core/utils.dart';
import '../services/app_repository.dart';

/// Bob yoki she'r yozish uchun qulay muharrir ekrani.
class ChapterEditorScreen extends StatefulWidget {
  const ChapterEditorScreen({
    super.key,
    this.initialChapter,
    required this.chapterNumber,
  });

  final ChapterDraftInput? initialChapter;
  final int chapterNumber;

  @override
  State<ChapterEditorScreen> createState() => _ChapterEditorScreenState();
}

class _ChapterEditorScreenState extends State<ChapterEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialChapter?.title ?? '${widget.chapterNumber}-bob',
    );
    _contentController = TextEditingController(
      text: widget.initialChapter?.content ?? '',
    );
    _contentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      AppUtils.showMessage(
        context,
        "Iltimos, bob sarlavhasini kiriting.",
        isError: true,
      );
      return;
    }
    if (content.isEmpty) {
      AppUtils.showMessage(
        context,
        "Iltimos, bob matnini yozing.",
        isError: true,
      );
      return;
    }

    Navigator.of(context).pop(
      ChapterDraftInput(
        id: widget.initialChapter?.id,
        title: title,
        content: content,
        audioUrl: widget.initialChapter?.audioUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppUtils.countWords(_contentController.text);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialChapter == null ? 'Yangi bob' : 'Bobni tahrirlash',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: _save,
              child: const Text('Saqlash'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: 'serif',
                  ),
              decoration: const InputDecoration(
                hintText: "Bob yoki she'r sarlavhasi...",
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontFamily: 'serif',
                      fontSize: 17,
                      height: 1.65,
                    ),
                decoration: const InputDecoration(
                  hintText: "Shu yerga asaringiz matnini yozing...",
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(Icons.notes_rounded, size: 16, color: colors.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    "$words ta so'z · ~${AppUtils.estimateReadingMinutes(_contentController.text)} daqiqa mutolaa",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
