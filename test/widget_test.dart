// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/constants/note_colors.dart';
import 'package:notes_app/database/notes_database.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/screens/note_editor_screen.dart';
import 'package:notes_app/widgets/note_card.dart';

class FakeNotesRepository implements NotesRepository {
  final List<Note> _store;
  int _nextId = 1;

  FakeNotesRepository([List<Note>? initial]) : _store = [...?initial] {
    for (final note in _store) {
      if (note.id != null && note.id! >= _nextId) {
        _nextId = note.id! + 1;
      }
    }
  }

  @override
  Future<List<Note>> getNotes() async {
    final copy = [..._store];
    copy.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      final cmp = b.updatedAt.compareTo(a.updatedAt);
      if (cmp != 0) return cmp;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return copy;
  }

  @override
  Future<Note> addNote(Note note) async {
    final saved = note.copyWith(id: _nextId++);
    _store.add(saved);
    return saved;
  }

  @override
  Future<int> updateNote(Note note) async {
    final index = _store.indexWhere((n) => n.id == note.id);
    if (index == -1) return 0;
    _store[index] = note;
    return 1;
  }

  @override
  Future<int> deleteNote(int id) async {
    final before = _store.length;
    _store.removeWhere((n) => n.id == id);
    return before - _store.length;
  }
}

void main() {
  group('Note model', () {
    test('serializes and deserializes with pin and category fields', () {
      const note = Note(
        id: 1,
        title: 'Shopping List',
        description: '- [x] Almond milk\n- [ ] Whole wheat bread',
        createdAt: '2026-12-20T10:00:00.000',
        updatedAt: '2026-12-21T12:00:00.000',
        colorIndex: 1,
        isPinned: true,
        category: 'Personal',
      );

      final map = note.toMap(includeId: true);
      final restored = Note.fromMap(map);

      expect(restored.id, 1);
      expect(restored.title, 'Shopping List');
      expect(restored.isPinned, isTrue);
      expect(restored.category, 'Personal');
      expect(restored.hasChecklist, isTrue);
      expect(restored.checklistItems.length, 2);
      expect(restored.checklistItems.first.checked, isTrue);
      expect(restored.checklistItems.last.checked, isFalse);
    });

    test('matchesQuery searches title, description, and category', () {
      const note = Note(
        title: 'Flutter Refactor',
        description: 'Optimize list rendering',
        createdAt: '2026-12-21T10:00:00.000',
        updatedAt: '2026-12-21T10:00:00.000',
        category: 'Work',
      );

      expect(note.matchesQuery('flutter'), isTrue);
      expect(note.matchesQuery('RENDERING'), isTrue);
      expect(note.matchesQuery('work'), isTrue);
      expect(note.matchesQuery('   '), isTrue);
      expect(note.matchesQuery('kotlin'), isFalse);
    });
  });

  group('NoteColors', () {
    test('normalizes out-of-range color indices safely', () {
      expect(NoteColors.normalizeIndex(-5), 0);
      expect(NoteColors.normalizeIndex(999), 0);
      expect(
        NoteColors.surfaceFor(999, Brightness.light),
        NoteColors.styles.first.lightSurface,
      );
      expect(
        NoteColors.surfaceFor(999, Brightness.dark),
        NoteColors.styles.first.darkSurface,
      );
    });
  });

  group('NoteCard widget', () {
    testWidgets('renders title, category badge, pin icon, and checklist', (
      tester,
    ) async {
      var tapped = false;
      var longPressed = false;

      const note = Note(
        id: 7,
        title: 'Grocery List',
        description: '- [x] Almond milk\n- [ ] Avocados',
        createdAt: '2026-12-21T08:00:00.000',
        updatedAt: '2026-12-21T08:00:00.000',
        colorIndex: 1,
        isPinned: true,
        category: 'Personal',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 220,
              child: NoteCard(
                note: note,
                onTap: () => tapped = true,
                onLongPress: () => longPressed = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Grocery List'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('Almond milk'), findsOneWidget);
      expect(find.text('Avocados'), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_rounded), findsOneWidget);

      await tester.tap(find.text('Grocery List'));
      expect(tapped, isTrue);

      await tester.longPress(find.text('Grocery List'));
      expect(longPressed, isTrue);
    });
  });

  group('NoteEditorScreen & NotesApp flows', () {
    testWidgets('creates a note via full-screen editor and displays it', (
      tester,
    ) async {
      final repo = FakeNotesRepository();

      await tester.pumpWidget(
        NotesApp(repository: repo, initialThemeMode: ThemeMode.light),
      );
      await tester.pumpAndSettle();

      expect(find.text('No notes yet'), findsOneWidget);

      await tester.tap(find.text('New Note'));
      await tester.pumpAndSettle();

      expect(find.byType(NoteEditorScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Q1 Product Ideas');
      await tester.tap(find.byTooltip('Checklist item'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField).last,
        '- [ ] Mobile redesign\n- [x] Dark mode theme',
      );
      await tester.tap(find.byTooltip('Pin note'));
      await tester.tap(find.byTooltip('Save note'));
      await tester.pumpAndSettle();

      expect(find.text('PINNED'), findsOneWidget);
      expect(find.text('Q1 Product Ideas'), findsOneWidget);
      expect(find.text('Mobile redesign'), findsOneWidget);
      expect(find.text('1 note'), findsOneWidget);
    });

    testWidgets('filters by category, searches, toggles layout and theme', (
      tester,
    ) async {
      final repo = FakeNotesRepository([
        const Note(
          id: 1,
          title: 'Sprint Plan',
          description: 'Ship hybrid UI',
          createdAt: '2026-12-21T10:00:00.000',
          updatedAt: '2026-12-21T10:00:00.000',
          colorIndex: 2,
          isPinned: true,
          category: 'Work',
        ),
        const Note(
          id: 2,
          title: 'Weekend Trip',
          description: 'Packing list and cabin code',
          createdAt: '2026-12-20T10:00:00.000',
          updatedAt: '2026-12-20T10:00:00.000',
          colorIndex: 0,
          category: 'Personal',
        ),
      ]);

      await tester.pumpWidget(
        NotesApp(repository: repo, initialThemeMode: ThemeMode.light),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 notes'), findsOneWidget);
      expect(find.text('PINNED'), findsOneWidget);
      expect(find.text('OTHERS'), findsOneWidget);

      // Filter by Work chip
      await tester.tap(find.byKey(const ValueKey('filter_Work')));
      await tester.pumpAndSettle();
      expect(find.text('Sprint Plan'), findsOneWidget);
      expect(find.text('Weekend Trip'), findsNothing);

      // Reset to All and search
      await tester.tap(find.byKey(const ValueKey('filter_All')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'cabin');
      await tester.pumpAndSettle();
      expect(find.text('Weekend Trip'), findsOneWidget);
      expect(find.text('Sprint Plan'), findsNothing);

      // Clear search
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Sprint Plan'), findsOneWidget);

      // Toggle list view & dark mode
      await tester.tap(find.byTooltip('Switch to list view'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to masonry grid'), findsOneWidget);

      await tester.tap(find.byTooltip('Switch to dark mode'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    });

    testWidgets('deletes note via long-press sheet and supports Undo', (
      tester,
    ) async {
      final repo = FakeNotesRepository([
        const Note(
          id: 1,
          title: 'Temporary Note',
          description: 'Delete me',
          createdAt: '2026-12-21T10:00:00.000',
          updatedAt: '2026-12-21T10:00:00.000',
        ),
      ]);

      await tester.pumpWidget(
        NotesApp(repository: repo, initialThemeMode: ThemeMode.light),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Temporary Note'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete note'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Temporary Note'), findsNothing);
      expect(find.text('Note deleted'), findsOneWidget);

      // Undo deletion
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Temporary Note'), findsOneWidget);
    });
  });
}
