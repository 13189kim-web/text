# RegexPen

정규식 기반 텍스트 교정교열 앱 (Flutter Android)

## Features

### Core Features
- **Text Editor**: Line numbers, syntax highlighting, undo/redo
- **Regex Find & Replace**: Full regex support with flags (case-insensitive, multiline, dotAll)
- **Batch Replacement**: Create and manage replacement rules, apply multiple rules at once
- **Korean Josa Correction**: Automatic correction of 17 types of Korean particles
- **Diff Preview**: Visual comparison of changes before applying

### Additional Features
- **Replacement History**: Track and restore previous replacements
- **Regex Templates**: Built-in and custom regex patterns
- **File Support**: .txt and .docx file handling
- **i18n**: Korean and English localization
- **Theme**: Light, Dark, and System themes

## Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
│       ├── korean_josa_utils.dart
│       ├── regex_utils.dart
│       └── file_utils.dart
├── data/
│   ├── database/
│   ├── models/
│   └── repositories/
├── features/
│   ├── editor/
│   ├── find_replace/
│   ├── batch_replace/
│   ├── josa_correction/
│   ├── history/
│   ├── templates/
│   ├── settings/
│   └── home/
├── l10n/
└── shared/
    └── widgets/
```

## Dependencies

- **State Management**: flutter_riverpod
- **Database**: drift (SQLite)
- **File Handling**: file_picker, share_plus, archive
- **UI**: google_fonts, flutter_slidable
- **Utils**: intl, shared_preferences

## Getting Started

1. Install Flutter SDK
2. Clone this repository
3. Run `flutter pub get`
4. Generate database code: `flutter pub run build_runner build`
5. Run the app: `flutter run`

## Korean Josa Types (17종)

1. 이/가 - Subject marker
2. 을/를 - Object marker
3. 은/는 - Topic marker
4. 과/와 - And (with)
5. 이랑/랑 - And (casual)
6. 이나/나 - Or
7. 이든/든 - Whether
8. 이라도/라도 - Even if
9. 이라고/라고 - Called/named
10. 이라/라 (지정) - Is (designation)
11. 이란/란 - Called (topic)
12. 아/야 - Vocative
13. 으로/로 - Direction/means
14. 이야말로/야말로 - Indeed
15. 이에요/예요 - Copula (polite)
16. 이라/라 (인용) - Quotative
17. 이/가 (보격) - Complement marker

## License

MIT License
