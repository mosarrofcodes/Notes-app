// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:notes_app/constants/note_colors.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/theme/app_theme.dart';

enum NoteEditorAction { saved, deleted }

class NoteEditorResult {
  final NoteEditorAction action;
  final Note note;

  const NoteEditorResult._(this.action, this.note);

  const NoteEditorResult.saved(Note note)
    : this._(NoteEditorAction.saved, note);

  const NoteEditorResult.deleted(Note note)
    : this._(NoteEditorAction.deleted, note);
}

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late int _selectedColorIndex;
  late bool _isPinned;
  late String _category;
  bool _isPopping = false;

  @override
  void initState() {
    super.initState();
    _selectedColorIndex = NoteColors.normalizeIndex(
      widget.note?.colorIndex ?? 3,
    );
    _isPinned = widget.note?.isPinned ?? false;
    _category = widget.note?.category ?? '';
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.note?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final trimmedTitle = _titleController.text.trim();
    final trimmedDesc = _descriptionController.text.trim();
    final existing = widget.note;
    if (existing == null) {
      return trimmedTitle.isNotEmpty || trimmedDesc.isNotEmpty;
    }
    return trimmedTitle != existing.title ||
        trimmedDesc != existing.description ||
        _selectedColorIndex != existing.colorIndex ||
        _isPinned != existing.isPinned ||
        _category != existing.category;
  }

  Note? _buildNoteIfValid() {
    final trimmedTitle = _titleController.text.trim();
    final trimmedDesc = _descriptionController.text.trim();
    if (trimmedTitle.isEmpty && trimmedDesc.isEmpty) {
      return null;
    }
    final now = DateTime.now().toIso8601String();
    final existing = widget.note;
    if (existing == null) {
      return Note(
        title: trimmedTitle,
        description: trimmedDesc,
        createdAt: now,
        updatedAt: now,
        colorIndex: _selectedColorIndex,
        isPinned: _isPinned,
        category: _category,
      );
    }
    return existing.copyWith(
      title: trimmedTitle,
      description: trimmedDesc,
      updatedAt: now,
      colorIndex: _selectedColorIndex,
      isPinned: _isPinned,
      category: _category,
    );
  }

  void _saveAndClose({bool showEmptyHint = false}) {
    if (_isPopping) return;
    final note = _buildNoteIfValid();
    if (note == null) {
      if (showEmptyHint) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Add a title or some text before saving.'),
            ),
          );
        return;
      }
      _isPopping = true;
      Navigator.pop(context);
      return;
    }

    if (!_hasChanges) {
      _isPopping = true;
      Navigator.pop(context);
      return;
    }

    _isPopping = true;
    Navigator.pop(context, NoteEditorResult.saved(note));
  }

  Future<void> _handleDelete() async {
    final existing = widget.note;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete note?'),
          content: const Text(
            'This note will be removed from your collection. You can undo right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      _isPopping = true;
      Navigator.pop(context, NoteEditorResult.deleted(existing));
    }
  }

  Future<void> _copyToClipboard() async {
    final parts = <String>[
      if (_titleController.text.trim().isNotEmpty) _titleController.text.trim(),
      if (_descriptionController.text.trim().isNotEmpty)
        _descriptionController.text.trim(),
    ];
    if (parts.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: parts.join('\n\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Copied note to clipboard')));
  }

  void _toggleOrInsertChecklist() {
    final text = _descriptionController.text;
    final selection = _descriptionController.selection;
    final cursor = selection.isValid ? selection.baseOffset : text.length;
    final safeCursor = cursor.clamp(0, text.length);

    final lineStart = safeCursor == 0
        ? 0
        : text.lastIndexOf('\n', safeCursor - 1) + 1;
    final lineEndIndex = text.indexOf('\n', safeCursor);
    final lineEnd = lineEndIndex == -1 ? text.length : lineEndIndex;
    final currentLine = text.substring(lineStart, lineEnd);

    String replacement;
    int newCursor;
    if (currentLine.startsWith('- [ ] ')) {
      replacement = '- [x] ${currentLine.substring(6)}';
      newCursor = safeCursor;
    } else if (currentLine.startsWith('- [x] ') ||
        currentLine.startsWith('- [X] ')) {
      replacement = '- [ ] ${currentLine.substring(6)}';
      newCursor = safeCursor;
    } else if (currentLine.trim().isEmpty) {
      replacement = '- [ ] ';
      newCursor = lineStart + replacement.length;
    } else {
      replacement = '- [ ] $currentLine';
      newCursor = safeCursor + 6;
    }

    final updatedText = text.replaceRange(lineStart, lineEnd, replacement);
    _descriptionController.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(
        offset: newCursor.clamp(0, updatedText.length),
      ),
    );
  }

  void _insertBulletPoint() {
    final text = _descriptionController.text;
    final selection = _descriptionController.selection;
    final cursor = selection.isValid ? selection.baseOffset : text.length;
    final safeCursor = cursor.clamp(0, text.length);

    final lineStart = safeCursor == 0
        ? 0
        : text.lastIndexOf('\n', safeCursor - 1) + 1;
    final lineEndIndex = text.indexOf('\n', safeCursor);
    final lineEnd = lineEndIndex == -1 ? text.length : lineEndIndex;
    final currentLine = text.substring(lineStart, lineEnd);

    String replacement;
    int newCursor;
    if (currentLine.startsWith('• ')) {
      replacement = currentLine.substring(2);
      newCursor = (safeCursor - 2).clamp(
        lineStart,
        lineStart + replacement.length,
      );
    } else {
      replacement = '• $currentLine';
      newCursor = safeCursor + 2;
    }

    final updatedText = text.replaceRange(lineStart, lineEnd, replacement);
    _descriptionController.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(
        offset: newCursor.clamp(0, updatedText.length),
      ),
    );
  }

  Future<void> _showCategoryPicker() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkBorder
                          : AppTheme.lightBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose Category',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('None'),
                      selected: _category.isEmpty,
                      onSelected: (_) => Navigator.pop(context, ''),
                    ),
                    for (final tag in NoteCategories.tags)
                      ChoiceChip(
                        label: Text(tag),
                        selected: _category == tag,
                        onSelected: (_) => Navigator.pop(context, tag),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _category = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final canvasColor = isDark
        ? AppTheme.darkBackground
        : NoteColors.surfaceFor(_selectedColorIndex, Brightness.light);
    final inkColor = isDark ? AppTheme.darkInk : AppTheme.lightInk;
    final mutedColor = isDark
        ? AppTheme.darkMuted
        : AppTheme.lightInk.withValues(alpha: 0.55);
    final toolbarColor = isDark
        ? AppTheme.darkSurface
        : Colors.white.withValues(alpha: 0.88);
    final toolbarBorder = isDark
        ? AppTheme.darkBorder
        : NoteColors.borderFor(_selectedColorIndex, Brightness.light);

    final timestampText = widget.note != null
        ? widget.note!.editedSubtitle
        : 'New note • ${DateFormat('MMM d, h:mm a').format(DateTime.now())}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _saveAndClose();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        color: canvasColor,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: inkColor,
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: _saveAndClose,
            ),
            actions: [
              IconButton(
                tooltip: _isPinned ? 'Unpin note' : 'Pin note',
                icon: Icon(
                  _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  color: _isPinned
                      ? (isDark
                            ? NoteColors.accentFor(_selectedColorIndex)
                            : AppTheme.lightInk)
                      : mutedColor,
                ),
                onPressed: () {
                  setState(() => _isPinned = !_isPinned);
                },
              ),
              IconButton(
                tooltip: 'Save note',
                icon: const Icon(Icons.check_rounded),
                onPressed: () => _saveAndClose(showEmptyHint: true),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options',
                icon: Icon(Icons.more_horiz_rounded, color: inkColor),
                onSelected: (value) {
                  if (value == 'copy') {
                    _copyToClipboard();
                  } else if (value == 'category') {
                    _showCategoryPicker();
                  } else if (value == 'delete') {
                    _handleDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'category',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.label_outline_rounded, size: 20),
                      title: Text('Category'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'copy',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.copy_rounded, size: 20),
                      title: Text('Copy text'),
                    ),
                  ),
                  if (widget.note != null)
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: Text(
                          'Delete',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timestampText,
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        maxLines: null,
                        style: TextStyle(
                          color: inkColor,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.25,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Title',
                          hintStyle: TextStyle(
                            color: mutedColor.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w700,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _showCategoryPicker,
                        child: _EditorCategoryPill(
                          category: _category,
                          isDark: isDark,
                          mutedColor: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _descriptionController,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        maxLines: null,
                        minLines: 12,
                        style: TextStyle(
                          color: inkColor.withValues(alpha: 0.9),
                          fontSize: 16,
                          height: 1.6,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Start writing... Use toolbar for checklists & bullets',
                          hintStyle: TextStyle(
                            color: mutedColor.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: toolbarColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: toolbarBorder, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.3 : 0.06,
                          ),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(
                                NoteColors.styles.length,
                                (index) {
                                  final style = NoteColors.styles[index];
                                  final isSelected =
                                      _selectedColorIndex == index;
                                  final dotColor = isDark
                                      ? style.accent
                                      : style.lightSurface;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(
                                          () => _selectedColorIndex = index,
                                        );
                                      },
                                      child: Tooltip(
                                        message: style.name,
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 160,
                                          ),
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            color: dotColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? inkColor
                                                  : (isDark
                                                        ? Colors.white
                                                              .withValues(
                                                                alpha: 0.2,
                                                              )
                                                        : style.lightBorder),
                                              width: isSelected ? 2 : 1.2,
                                            ),
                                          ),
                                          child: isSelected
                                              ? Icon(
                                                  Icons.check_rounded,
                                                  size: 14,
                                                  color: isDark
                                                      ? AppTheme.darkBackground
                                                      : AppTheme.lightInk,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          color: toolbarBorder,
                        ),
                        IconButton(
                          tooltip: 'Checklist item',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.check_box_outlined,
                            size: 20,
                            color: inkColor,
                          ),
                          onPressed: _toggleOrInsertChecklist,
                        ),
                        IconButton(
                          tooltip: 'Bullet point',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.format_list_bulleted_rounded,
                            size: 20,
                            color: inkColor,
                          ),
                          onPressed: _insertBulletPoint,
                        ),
                        IconButton(
                          tooltip: 'Category',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.label_outline_rounded,
                            size: 20,
                            color: inkColor,
                          ),
                          onPressed: _showCategoryPicker,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorCategoryPill extends StatelessWidget {
  final String category;
  final bool isDark;
  final Color mutedColor;

  const _EditorCategoryPill({
    required this.category,
    required this.isDark,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final hasCategory = category.isNotEmpty;
    final badgeColor = hasCategory
        ? NoteCategories.badgeColor(
            category,
            isDark ? Brightness.dark : Brightness.light,
          )
        : mutedColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasCategory
            ? badgeColor.withValues(alpha: isDark ? 0.22 : 0.14)
            : (isDark
                  ? AppTheme.darkSurface
                  : Colors.black.withValues(alpha: 0.05)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasCategory
              ? badgeColor.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasCategory ? Icons.label_rounded : Icons.add_rounded,
            size: 14,
            color: badgeColor,
          ),
          const SizedBox(width: 5),
          Text(
            hasCategory ? category : 'Add tag',
            style: TextStyle(
              color: badgeColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
