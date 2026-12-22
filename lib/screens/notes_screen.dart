// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:notes_app/constants/note_colors.dart';
import 'package:notes_app/database/notes_database.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/screens/note_editor_screen.dart';
import 'package:notes_app/theme/app_theme.dart';
import 'package:notes_app/widgets/masonry_notes_grid.dart';
import 'package:notes_app/widgets/note_card.dart';

class NotesScreen extends StatefulWidget {
  final NotesRepository? repository;
  final VoidCallback? onToggleTheme;

  const NotesScreen({super.key, this.repository, this.onToggleTheme});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  NotesRepository get _repository =>
      widget.repository ?? NotesDatabase.instance;

  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _selectedFilter = NoteCategories.all;
  bool _isGridView = true;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _repository.getNotes();
      if (!mounted) return;
      setState(() {
        _notes = data;
        _filteredNotes = _computeFiltered(
          data,
          _searchController.text,
          _selectedFilter,
        );
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load notes. Please try again.';
        _isLoading = false;
      });
    }
  }

  List<Note> _computeFiltered(List<Note> source, String query, String filter) {
    return source.where((note) {
      if (!note.matchesQuery(query)) return false;
      if (filter == NoteCategories.all) return true;
      if (filter == NoteCategories.pinned) return note.isPinned;
      return note.category == filter;
    }).toList();
  }

  void _refreshFiltered() {
    setState(() {
      _filteredNotes = _computeFiltered(
        _notes,
        _searchController.text,
        _selectedFilter,
      );
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedFilter = NoteCategories.all;
      _filteredNotes = _notes;
    });
  }

  void _showSnackBar(String message, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _openEditor({Note? note}) async {
    final result = await Navigator.of(context).push<NoteEditorResult>(
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );

    if (result == null || !mounted) return;

    if (result.action == NoteEditorAction.saved) {
      try {
        if (result.note.id == null) {
          await _repository.addNote(result.note);
        } else {
          await _repository.updateNote(result.note);
        }
        await _fetchNotes();
      } catch (_) {
        _showSnackBar('Could not save note. Please try again.');
      }
    } else if (result.action == NoteEditorAction.deleted) {
      await _deleteNoteWithUndo(result.note);
    }
  }

  Future<void> _togglePin(Note note) async {
    try {
      await _repository.updateNote(note.copyWith(isPinned: !note.isPinned));
      await _fetchNotes();
      _showSnackBar(note.isPinned ? 'Note unpinned' : 'Note pinned to top');
    } catch (_) {
      _showSnackBar('Could not update pin state.');
    }
  }

  Future<void> _updateNoteQuick(Note updated) async {
    try {
      await _repository.updateNote(updated);
      await _fetchNotes();
    } catch (_) {
      _showSnackBar('Could not update note.');
    }
  }

  Future<void> _confirmAndDeleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete note?'),
          content: const Text('Are you sure you want to delete this note?'),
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
      await _deleteNoteWithUndo(note);
    }
  }

  Future<void> _deleteNoteWithUndo(Note note) async {
    final noteId = note.id;
    if (noteId == null) return;

    try {
      await _repository.deleteNote(noteId);
      await _fetchNotes();
      _showSnackBar(
        'Note deleted',
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              await _repository.addNote(
                Note(
                  title: note.title,
                  description: note.description,
                  createdAt: note.createdAt,
                  updatedAt: note.updatedAt,
                  colorIndex: note.colorIndex,
                  isPinned: note.isPinned,
                  category: note.category,
                ),
              );
              await _fetchNotes();
            } catch (_) {
              _showSnackBar('Could not restore note.');
            }
          },
        ),
      );
    } catch (_) {
      _showSnackBar('Could not delete note. Please try again.');
    }
  }

  Future<void> _showNoteActionsSheet(Note note) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                const SizedBox(height: 14),
                Text(
                  note.title.trim().isEmpty ? 'Untitled' : note.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(NoteColors.styles.length, (index) {
                    final style = NoteColors.styles[index];
                    final isSelected = note.colorIndex == index;
                    final dotColor = isDark ? style.accent : style.lightSurface;
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _updateNoteQuick(note.copyWith(colorIndex: index));
                      },
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? (isDark ? Colors.white : AppTheme.lightInk)
                                : (isDark
                                      ? AppTheme.darkBorder
                                      : style.lightBorder),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: isDark
                                    ? AppTheme.darkBackground
                                    : AppTheme.lightInk,
                              )
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('No tag'),
                      selected: note.category.isEmpty,
                      onSelected: (_) {
                        Navigator.pop(sheetContext);
                        _updateNoteQuick(note.copyWith(category: ''));
                      },
                    ),
                    for (final tag in NoteCategories.tags)
                      ChoiceChip(
                        label: Text(tag),
                        selected: note.category == tag,
                        onSelected: (_) {
                          Navigator.pop(sheetContext);
                          _updateNoteQuick(note.copyWith(category: tag));
                        },
                      ),
                  ],
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    note.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                  ),
                  title: Text(note.isPinned ? 'Unpin note' : 'Pin to top'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _togglePin(note);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Delete note',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmAndDeleteNote(note);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoteCollection(List<Note> items) {
    if (_isGridView) {
      return MasonryNotesGrid(
        notes: items,
        itemBuilder: (context, note) => NoteCard(
          note: note,
          isListView: false,
          onTap: () => _openEditor(note: note),
          onLongPress: () => _showNoteActionsSheet(note),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          NoteCard(
            note: items[i],
            isListView: true,
            onTap: () => _openEditor(note: items[i]),
            onLongPress: () => _showNoteActionsSheet(items[i]),
          ),
          if (i != items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildBody(bool isDark) {
    final mutedColor = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(_errorMessage!, style: TextStyle(color: mutedColor)),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: _fetchNotes,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.note_alt_outlined,
                size: 72,
                color: mutedColor.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 14),
              const Text(
                'No notes yet',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Capture ideas, tasks, and checklists with + New Note.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor, fontSize: 14, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredNotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: mutedColor.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 12),
            const Text(
              'No matching notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      );
    }

    final showPinnedSections = _selectedFilter == NoteCategories.all;
    final pinnedNotes = _filteredNotes.where((n) => n.isPinned).toList();
    final otherNotes = _filteredNotes.where((n) => !n.isPinned).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      children: [
        if (showPinnedSections && pinnedNotes.isNotEmpty) ...[
          _SectionLabel(label: 'PINNED', color: mutedColor),
          const SizedBox(height: 10),
          _buildNoteCollection(pinnedNotes),
          if (otherNotes.isNotEmpty) ...[
            const SizedBox(height: 22),
            _SectionLabel(label: 'OTHERS', color: mutedColor),
            const SizedBox(height: 10),
            _buildNoteCollection(otherNotes),
          ],
        ] else
          _buildNoteCollection(_filteredNotes),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? AppTheme.darkInk : AppTheme.lightInk;
    final mutedColor = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;
    final surfaceColor = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final activeAccent = isDark ? AppTheme.darkAccent : AppTheme.lightInk;

    final isFiltering =
        _searchController.text.trim().isNotEmpty ||
        _selectedFilter != NoteCategories.all;
    final countSubtitle = isFiltering
        ? '${_filteredNotes.length} of ${_notes.length} notes'
        : '${_notes.length} ${_notes.length == 1 ? 'note' : 'notes'}';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        backgroundColor: activeAccent,
        foregroundColor: Colors.white,
        elevation: isDark ? 4 : 2,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Note',
          style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.1),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Notes',
                          style: TextStyle(
                            color: inkColor,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          countSubtitle,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _isGridView
                        ? 'Switch to list view'
                        : 'Switch to masonry grid',
                    icon: Icon(
                      _isGridView
                          ? Icons.view_agenda_outlined
                          : Icons.grid_view_rounded,
                      color: inkColor,
                    ),
                    onPressed: () {
                      setState(() => _isGridView = !_isGridView);
                    },
                  ),
                  if (widget.onToggleTheme != null)
                    IconButton(
                      tooltip: isDark
                          ? 'Switch to light mode'
                          : 'Switch to dark mode',
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: inkColor,
                      ),
                      onPressed: widget.onToggleTheme,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => _refreshFiltered(),
                style: TextStyle(color: inkColor, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search notes, tags...',
                  hintStyle: TextStyle(color: mutedColor),
                  prefixIcon: Icon(Icons.search_rounded, color: mutedColor),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: mutedColor,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _refreshFiltered();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: surfaceColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: borderColor, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: activeAccent, width: 1.4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: NoteCategories.filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = NoteCategories.filters[index];
                  final isSelected = _selectedFilter == filter;
                  return GestureDetector(
                    key: ValueKey('filter_$filter'),
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
                        _filteredNotes = _computeFiltered(
                          _notes,
                          _searchController.text,
                          _selectedFilter,
                        );
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? activeAccent : surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? activeAccent : borderColor,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected ? Colors.white : inkColor,
                          fontSize: 13.5,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: _buildBody(isDark)),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _SectionLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
      ),
    );
  }
}
