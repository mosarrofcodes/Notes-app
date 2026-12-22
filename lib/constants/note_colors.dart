// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class NoteColorStyle {
  final String name;
  final Color lightSurface;
  final Color lightBorder;
  final Color darkSurface;
  final Color darkBorder;
  final Color accent;

  const NoteColorStyle({
    required this.name,
    required this.lightSurface,
    required this.lightBorder,
    required this.darkSurface,
    required this.darkBorder,
    required this.accent,
  });
}

class NoteColors {
  NoteColors._();

  static const List<NoteColorStyle> styles = [
    NoteColorStyle(
      name: 'Rose',
      lightSurface: Color(0xFFFDE8EC),
      lightBorder: Color(0xFFF3C6D0),
      darkSurface: Color(0xFF271D23),
      darkBorder: Color(0xFF422C38),
      accent: Color(0xFFF472B6),
    ),
    NoteColorStyle(
      name: 'Sage',
      lightSurface: Color(0xFFE6F4EA),
      lightBorder: Color(0xFFC2E0CB),
      darkSurface: Color(0xFF1A2520),
      darkBorder: Color(0xFF2B4036),
      accent: Color(0xFF4ADE80),
    ),
    NoteColorStyle(
      name: 'Sky',
      lightSurface: Color(0xFFE4F1FE),
      lightBorder: Color(0xFFC0DCF7),
      darkSurface: Color(0xFF1A222E),
      darkBorder: Color(0xFF2B3B52),
      accent: Color(0xFF60A5FA),
    ),
    NoteColorStyle(
      name: 'Butter',
      lightSurface: Color(0xFFFEF6D6),
      lightBorder: Color(0xFFEDE0A8),
      darkSurface: Color(0xFF262319),
      darkBorder: Color(0xFF423B26),
      accent: Color(0xFFFBBF24),
    ),
    NoteColorStyle(
      name: 'Lavender',
      lightSurface: Color(0xFFF1E7FA),
      lightBorder: Color(0xFFD9C5ED),
      darkSurface: Color(0xFF211C2D),
      darkBorder: Color(0xFF382D4F),
      accent: Color(0xFFA78BFA),
    ),
    NoteColorStyle(
      name: 'Peach',
      lightSurface: Color(0xFFFDECE2),
      lightBorder: Color(0xFFF2CDB8),
      darkSurface: Color(0xFF281F1A),
      darkBorder: Color(0xFF453228),
      accent: Color(0xFFFB923C),
    ),
    NoteColorStyle(
      name: 'Mist',
      lightSurface: Color(0xFFECEFF3),
      lightBorder: Color(0xFFD3DAE2),
      darkSurface: Color(0xFF1C2029),
      darkBorder: Color(0xFF2E3444),
      accent: Color(0xFF94A3B8),
    ),
  ];

  static List<Color> get palette =>
      styles.map((style) => style.lightSurface).toList(growable: false);

  static int normalizeIndex(int index) {
    if (index >= 0 && index < styles.length) {
      return index;
    }
    return 0;
  }

  static NoteColorStyle styleFor(int index) {
    return styles[normalizeIndex(index)];
  }

  static Color surfaceFor(int index, Brightness brightness) {
    final style = styleFor(index);
    return brightness == Brightness.dark
        ? style.darkSurface
        : style.lightSurface;
  }

  static Color borderFor(int index, Brightness brightness) {
    final style = styleFor(index);
    return brightness == Brightness.dark ? style.darkBorder : style.lightBorder;
  }

  static Color accentFor(int index) {
    return styleFor(index).accent;
  }

  static Color fromIndex(int index) => styleFor(index).lightSurface;
}

class NoteCategories {
  NoteCategories._();

  static const String all = 'All';
  static const String pinned = 'Pinned';

  static const List<String> tags = [
    'Work',
    'Personal',
    'Ideas',
    'Tasks',
    'Journal',
  ];

  static const List<String> filters = [all, pinned, ...tags];

  static Color badgeColor(String category, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (category) {
      case 'Work':
        return isDark ? const Color(0xFF6366F1) : const Color(0xFF4338CA);
      case 'Personal':
        return isDark ? const Color(0xFFF472B6) : const Color(0xFFBE185D);
      case 'Ideas':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
      case 'Tasks':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      case 'Journal':
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
      default:
        return isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    }
  }
}
