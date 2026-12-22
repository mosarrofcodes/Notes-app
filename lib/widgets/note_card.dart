// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:notes_app/constants/note_colors.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/theme/app_theme.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isListView;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.isListView = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final surfaceColor = NoteColors.surfaceFor(note.colorIndex, brightness);
    final borderColor = NoteColors.borderFor(note.colorIndex, brightness);
    final accentColor = NoteColors.accentFor(note.colorIndex);

    final titleColor = isDark ? AppTheme.darkInk : AppTheme.lightInk;
    final bodyColor = isDark
        ? AppTheme.darkMuted
        : AppTheme.lightInk.withValues(alpha: 0.72);
    final metaColor = isDark
        ? AppTheme.darkMuted.withValues(alpha: 0.8)
        : AppTheme.lightMuted;

    final hasTitle = note.title.trim().isNotEmpty;
    final hasCategory = note.category.trim().isNotEmpty;
    final checklist = note.checklistItems;

    return Material(
      color: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(isListView ? 16 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasCategory || note.isPinned) ...[
                Row(
                  children: [
                    if (hasCategory) _CategoryBadge(category: note.category),
                    const Spacer(),
                    if (note.isPinned)
                      Icon(
                        Icons.push_pin_rounded,
                        size: 15,
                        color: isDark ? accentColor : metaColor,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Text(
                hasTitle ? note.title : 'Untitled',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: isListView ? 17 : 16,
                  height: 1.25,
                  letterSpacing: -0.2,
                  color: hasTitle
                      ? titleColor
                      : titleColor.withValues(alpha: 0.45),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (checklist.isNotEmpty) ...[
                const SizedBox(height: 8),
                _ChecklistPreview(
                  items: checklist,
                  bodyColor: bodyColor,
                  accentColor: accentColor,
                  isDark: isDark,
                  maxItems: isListView ? 3 : 4,
                ),
              ] else if (note.description.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  note.description.trim(),
                  style: TextStyle(
                    color: bodyColor,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                  maxLines: isListView ? 3 : 6,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    note.formattedDate,
                    style: TextStyle(
                      color: metaColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  if (isDark)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String category;

  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final badgeColor = NoteCategories.badgeColor(category, brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withValues(
          alpha: brightness == Brightness.dark ? 0.2 : 0.12,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: badgeColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

class _ChecklistPreview extends StatelessWidget {
  final List<ChecklistLine> items;
  final Color bodyColor;
  final Color accentColor;
  final bool isDark;
  final int maxItems;

  const _ChecklistPreview({
    required this.items,
    required this.bodyColor,
    required this.accentColor,
    required this.isDark,
    required this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final visible = items.take(maxItems).toList();
    final remaining = items.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1.5),
                  child: Icon(
                    item.checked
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 15,
                    color: item.checked
                        ? (isDark ? accentColor : AppTheme.lightMuted)
                        : bodyColor.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.text,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: item.checked
                          ? bodyColor.withValues(alpha: 0.6)
                          : bodyColor,
                      decoration: item.checked
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '+$remaining more',
              style: TextStyle(
                fontSize: 11.5,
                color: bodyColor.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
