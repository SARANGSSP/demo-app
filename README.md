# Hacker News Reader — Flutter

A Flutter app for browsing Hacker News top stories and comments.

## Features

- **Home screen** — Paginated list of top stories (20 at a time, infinite scroll)
- **Detail screen** — Full story details + nested comments (up to 3 levels deep)
- **Collapsible comments** — Tap any comment to collapse/expand its subtree
- **Color-coded depth** — Each nesting level gets a distinct indent bar colour
- **Self-post support** — Renders HN HTML-formatted text bodies (Ask HN, etc.)
- **Relative timestamps** — "3 hours ago", "2 days ago", etc.
- **Pull-to-refresh** on both screens
- **Error states + retry** for network failures

## Project structure

```
lib/
├── main.dart                   # App entry point
├── models/
│   ├── story.dart              # Story data model
│   └── comment.dart            # Comment data model
├── services/
│   └── hn_service.dart         # All HN API calls (http)
├── screens/
│   ├── home_screen.dart        # Story list screen
│   └── detail_screen.dart      # Story detail + comments screen
├── widgets/
│   ├── story_tile.dart         # Single story row
│   └── comment_widget.dart     # Recursive comment tile
└── utils/
    ├── html_utils.dart         # HN HTML → Flutter RichText
    └── time_utils.dart         # Relative time formatting
```

## Setup

### Prerequisites
- Flutter SDK ≥ 3.10
- Android Studio / VS Code with Flutter plugin
- Android device / emulator (API 21+)

### Steps

```bash
# 1. Unzip and enter directory
cd hn_reader

# 2. Install dependencies
flutter pub get

# 3. Run on connected Android device / emulator
flutter run

# 4. Build a debug APK
flutter build apk --debug
```

The APK will be at `build/app/outputs/flutter-apk/app-debug.apk`.

## APIs used

| Endpoint | Purpose |
|---|---|
| `https://hacker-news.firebaseio.com/v0/topstories.json` | List of top story IDs |
| `https://hacker-news.firebaseio.com/v0/item/<id>.json` | Story / comment details |

## Dependencies

| Package | Use |
|---|---|
| `http` | Network requests |
| `html` | (available if you want richer HTML parsing) |
| `intl` | Date formatting helpers |

All are standard pub.dev packages with no special permissions beyond `INTERNET`.
