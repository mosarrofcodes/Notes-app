// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:notes_app/models/note.dart';

class MasonryNotesGrid extends StatelessWidget {
  final List<Note> notes;
  final Widget Function(BuildContext context, Note note) itemBuilder;
  final double spacing;

  const MasonryNotesGrid({
    super.key,
    required this.notes,
    required this.itemBuilder,
    this.spacing = 12,
  });

  double _estimateHeight(Note note) {
    var score = 72.0;
    if (note.category.isNotEmpty || note.isPinned) {
      score += 26;
    }
    if (note.title.trim().isNotEmpty) {
      score += note.title.length > 24 ? 44 : 26;
    }
    if (note.hasChecklist) {
      final count = note.checklistItems.length.clamp(1, 4);
      score += count * 24.0;
    } else if (note.description.trim().isNotEmpty) {
      final lineEstimate = (note.description.length / 26).ceil().clamp(1, 6);
      score += lineEstimate * 20.0;
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columnCount = width >= 920
            ? 4
            : width >= 600
            ? 3
            : 2;

        final columns = List<List<Note>>.generate(columnCount, (_) => []);
        final heights = List<double>.filled(columnCount, 0);

        for (final note in notes) {
          var shortestIndex = 0;
          for (var i = 1; i < columnCount; i++) {
            if (heights[i] < heights[shortestIndex]) {
              shortestIndex = i;
            }
          }
          columns[shortestIndex].add(note);
          heights[shortestIndex] += _estimateHeight(note);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columnCount, (colIndex) {
            final colNotes = columns[colIndex];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: colIndex == 0 ? 0 : spacing / 2,
                  right: colIndex == columnCount - 1 ? 0 : spacing / 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < colNotes.length; i++) ...[
                      itemBuilder(context, colNotes[i]),
                      if (i != colNotes.length - 1) SizedBox(height: spacing),
                    ],
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
