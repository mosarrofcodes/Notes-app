// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:notes_app/database/notes_database.dart';
import 'package:notes_app/screens/notes_screen.dart';
import 'package:notes_app/theme/app_theme.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatefulWidget {
  final NotesRepository? repository;
  final ThemeMode initialThemeMode;

  const NotesApp({
    super.key,
    this.repository,
    this.initialThemeMode = ThemeMode.system,
  });

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  void _toggleTheme(BuildContext context) {
    final currentBrightness = _themeMode == ThemeMode.system
        ? MediaQuery.platformBrightnessOf(context)
        : (_themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light);
    setState(() {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (innerContext) => NotesScreen(
          repository: widget.repository,
          onToggleTheme: () => _toggleTheme(innerContext),
        ),
      ),
    );
  }
}
