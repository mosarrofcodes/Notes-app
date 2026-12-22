# Notes App

A clean, offline-first Flutter notes application backed by SQLite (`sqflite`) featuring a **Hybrid Editorial + Midnight Focus** UI/UX design.

## Features

- **Hybrid Dual-Theme Design**
  - **Light Mode (Soft Editorial Masonry):** Warm off-white canvas (`#FAF9F6`), crisp pastel cards with subtle borders, and an extended `+ New Note` pill FAB.
  - **Dark Mode (Midnight Focus):** Deep slate canvas (`#12141A`), refined dark tonal cards (`#1C2029`) with subtle color tints and vibrant accent dots, plus a quick Light/Dark toggle in the header.
- **Full-Screen Distraction-Free Editor:** Auto-saves changes on back navigation, supports pin toggling, category tags, clipboard copy, and a floating bottom toolbar for color selection, checklists (`- [ ]`), and bullet lists (`•`).
- **Staggered Masonry Grid & List View:** Pure-Flutter height-balanced masonry grid with instant toggle to a clean vertical feed.
- **Organization & Search:** Pinned notes section (`PINNED` / `OTHERS`), horizontal filter chips (`All`, `Pinned`, `Work`, `Personal`, `Ideas`, `Tasks`, `Journal`), and instant search across titles, bodies, and tags.
- **Safe Card Actions:** Clutter-free cards with long-press quick action sheet (color, category, pin/unpin, delete) plus delete confirmation and **Undo** snackbar.
- **SQLite Persistence:** Typed `Note` model and versioned SQLite migrations (v1 → v2 → v3).

## Project Structure

```text
lib/
├── constants/
│   └── note_colors.dart        # Paired light/dark note color styles & categories
├── database/
│   └── notes_database.dart     # NotesRepository interface & SQLite v3 implementation
├── models/
│   └── note.dart               # Typed Note model & checklist line parser
├── screens/
│   ├── note_editor_screen.dart # Distraction-free full-screen note editor
│   └── notes_screen.dart       # Hybrid masonry/list home feed & search/filter UI
├── theme/
│   └── app_theme.dart          # Soft Editorial Light & Midnight Focus Dark themes
├── widgets/
│   ├── masonry_notes_grid.dart # Responsive staggered masonry grid
│   └── note_card.dart          # Dual-theme card with badges, pin & checklists
└── main.dart                   # App entry point & live theme switcher
```

## Run, Test & Install on Android

```bash
# Install packages
flutter pub get

# Static analysis & tests
flutter analyze
flutter test

# Build and install directly on a USB-connected Android phone (USB Debugging enabled)
flutter run --release

# Or build an APK to transfer and install on your phone
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```
