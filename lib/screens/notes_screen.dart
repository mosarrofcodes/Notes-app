import 'package:flutter/material.dart';
import 'package:notes_app/database/notes_database.dart';
import 'package:notes_app/screens/note_card.dart';
import 'package:notes_app/screens/note_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  List<Map<String, dynamic>> filteredNotes = [];
  bool isLoading = true;

  final List<Color> noteColors = [
    const Color(0xFFFFCDD2), // Red 100
    const Color(0xFFC8E6C9), // Green 100
    const Color(0xFFBBDEFB), // Blue 100
    const Color(0xFFFFF9C4), // Yellow 100
    const Color(0xFFE1BEE7), // Purple 100
    const Color.fromARGB(255, 146, 236, 121), // Deep Orange 100
    const Color(0xFFCFD8DC), // Blue Grey 100
  ];

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    setState(() => isLoading = true);
    final data = await NotesDatabase.instance.getNotes();
    setState(() {
      notes = data;
      filteredNotes = data;
      isLoading = false;
    });
  }

  void runFilter(String keyword) {
    List<Map<String, dynamic>> results = [];

    if (keyword.isEmpty) {
      results = notes;
    } else {
      results = notes
          .where(
            (note) =>
                note['title'].toLowerCase().contains(keyword.toLowerCase()) ||
                note['description'].toLowerCase().contains(
                  keyword.toLowerCase(),
                ),
          )
          .toList();
    }
    setState(() {
      filteredNotes = results;
    });
  }

  void showNoteDialog({
    int? id,
    String? title,
    String? content,
    int colorIndex = 0,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return NoteDialog(
          noteId: id,
          title: title,
          content: content,
          colorIndex: colorIndex,
          noteColors: noteColors,
          onNoteSaved:
              (
                newTitle,
                newDescription,
                selectedColorIndex,
                currentDate,
              ) async {
                if (id == null) {
                  await NotesDatabase.instance.addNote(
                    newTitle,
                    newDescription,
                    currentDate,
                    selectedColorIndex,
                  );
                } else {
                  await NotesDatabase.instance.updateNote(
                    id,
                    newTitle,
                    newDescription,
                    currentDate,
                    selectedColorIndex,
                  );
                }
                fetchNotes();
              },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Notes',
          style: TextStyle(
            color: Colors.black,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showNoteDialog();
        },
        backgroundColor: Colors.black87,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => runFilter(value),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notes.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "No notes found!",
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: GridView.builder(
                        itemCount: filteredNotes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                        itemBuilder: (context, index) {
                          final note = filteredNotes[index];
                          return NoteCard(
                            note: note,
                            noteColors: noteColors,
                            onDelete: () async {
                              await NotesDatabase.instance.delete(note['id']);
                              fetchNotes();
                            },
                            onTap: () {
                              showNoteDialog(
                                id: note['id'],
                                title: note['title'],
                                content: note['description'],
                                colorIndex: note['color'],
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
