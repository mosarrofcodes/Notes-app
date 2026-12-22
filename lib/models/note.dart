import 'package:intl/intl.dart';

class ChecklistLine {
  final bool checked;
  final String text;

  const ChecklistLine({required this.checked, required this.text});
}

class Note {
  final int? id;
  final String title;
  final String description;
  final String createdAt;
  final String updatedAt;
  final int colorIndex;
  final bool isPinned;
  final String category;

  const Note({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.colorIndex = 0,
    this.isPinned = false,
    this.category = '',
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    final created = (map['date'] as String?) ?? '';
    final updated = (map['updated_at'] as String?) ?? created;
    final rawPinned = map['is_pinned'];
    final pinned = rawPinned is bool
        ? rawPinned
        : (rawPinned as int? ?? 0) == 1;

    return Note(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      createdAt: created,
      updatedAt: updated,
      colorIndex: (map['color'] as int?) ?? 0,
      isPinned: pinned,
      category: (map['category'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'date': createdAt,
      'updated_at': updatedAt,
      'color': colorIndex,
      'is_pinned': isPinned ? 1 : 0,
      'category': category,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  Note copyWith({
    int? id,
    String? title,
    String? description,
    String? createdAt,
    String? updatedAt,
    int? colorIndex,
    bool? isPinned,
    String? category,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      colorIndex: colorIndex ?? this.colorIndex,
      isPinned: isPinned ?? this.isPinned,
      category: category ?? this.category,
    );
  }

  DateTime? get effectiveDateTime {
    final raw = updatedAt.isNotEmpty ? updatedAt : createdAt;
    return DateTime.tryParse(raw);
  }

  String get formattedDate {
    final parsed = effectiveDateTime;
    if (parsed == null) return updatedAt.isNotEmpty ? updatedAt : createdAt;
    final now = DateTime.now();
    if (parsed.year == now.year) {
      return DateFormat('MMM d').format(parsed);
    }
    return DateFormat('MMM d, yyyy').format(parsed);
  }

  String get editedSubtitle {
    final parsed = effectiveDateTime;
    if (parsed == null) return 'Edited $formattedDate';
    final now = DateTime.now();
    final diff = now.difference(parsed);
    if (diff.inMinutes < 1 && !diff.isNegative) {
      return 'Edited just now';
    }
    if (parsed.year == now.year &&
        parsed.month == now.month &&
        parsed.day == now.day) {
      return 'Edited today, ${DateFormat('h:mm a').format(parsed)}';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (parsed.year == yesterday.year &&
        parsed.month == yesterday.month &&
        parsed.day == yesterday.day) {
      return 'Edited yesterday, ${DateFormat('h:mm a').format(parsed)}';
    }
    return 'Edited ${DateFormat('MMM d, yyyy').format(parsed)}';
  }

  List<ChecklistLine> get checklistItems {
    final items = <ChecklistLine>[];
    for (final rawLine in description.split('\n')) {
      final trimmed = rawLine.trim();
      if (trimmed.startsWith('- [ ] ')) {
        items.add(ChecklistLine(checked: false, text: trimmed.substring(6)));
      } else if (trimmed.startsWith('- [x] ') || trimmed.startsWith('- [X] ')) {
        items.add(ChecklistLine(checked: true, text: trimmed.substring(6)));
      }
    }
    return items;
  }

  bool get hasChecklist => checklistItems.isNotEmpty;

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return title.toLowerCase().contains(normalized) ||
        description.toLowerCase().contains(normalized) ||
        category.toLowerCase().contains(normalized);
  }
}
