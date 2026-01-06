# AI Coding Agent Instructions for Test Ur Self Quiz App

## Project Overview

This is a Flutter educational quiz application called "Test Ur Self" that provides interactive quizzes for English grammar, Arabic language morphology, and 6th-grade science. The app is primarily designed for Arabic-speaking students with RTL support and Arabic UI text.

## Architecture & Data Flow

### Core Structure

- **Main Entry**: `lib/main.dart` - Sets up MaterialApp with Arabic localization (default locale: 'ar')
- **Navigation Flow**: SplashScreen (3s) → HomePage → Subject selection → QuizPage
- **Quiz Subjects**: English, Arabic Language (اللغة العربية), Science (العلوم - سادس ابتدائي)

### Question Storage Pattern

Questions are stored as JSON assets in subject-specific directories:

- `lib/3mtwst/english/` - English grammar questions
- `lib/3mtwst/my_language/` - Arabic morphology questions
- `lib/6ibtdaee/scincee/` - Science questions

**JSON Structure Variations**:

- English: Array of objects with `id`, `category`, `question`, `options`, `answer`, `points`
- Science/Arabic: Object with `subject`, `questions` array containing `id`, `question`, `options`, `correct_answer`, `points`, `reason`

### Quiz Logic Pattern

```dart
// Load and combine multiple JSON files
final files = ['quistions.json', 'quistions_backup.json', 'quistions_with_explanations.json'];
for (final file in files) {
  final raw = await rootBundle.loadString('lib/3mtwst/english/$file');
  final decoded = json.decode(raw);
  // Handle both array and object formats
  List<dynamic> questions = decoded is List ? decoded : decoded['questions'];
  allQuestions.addAll(questions);
}

// Shuffle and limit questions
allQuestions.shuffle();
if (allQuestions.length > 50) {
  allQuestions = allQuestions.sublist(0, 50);
}
```

## Key Patterns & Conventions

### UI/UX Patterns

- **Color Scheme**: Blue theme with `Colors.blue.shade900` for dialogs, `Colors.lightBlue.shade50` background
- **Feedback Dialogs**: Auto-close after 3s (correct) or 5s (wrong), dismissible by tap
- **Button Style**: Full-width elevated buttons with `Colors.blue.shade900` background
- **Arabic Text**: Use Arabic text directly in strings, rely on Flutter's RTL support

### State Management

- Simple StatefulWidget pattern for quiz state
- Track: `currentQuestionIndex`, `totalScore`, `correctAnswers`, `isQuizFinished`
- No complex state management libraries used

### Navigation Pattern

```dart
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const SubjectPage())
);
```

## Development Workflows

### Building & Running

```bash
flutter pub get
flutter run
# For specific platforms:
flutter run -d android
flutter run -d ios
flutter run -d web
```

### Testing Questions

Use Python scripts in `quiz/` directory:

```bash
# Run terminal quiz for testing
python quiz/quiz.py

# Generate explanations for questions
python quiz/add_explanations.py
```

### Asset Management

- Questions are bundled assets, not fetched from network
- Update `pubspec.yaml` assets section when adding new question files
- Python scripts help maintain question data quality

## Code Style & Linting

- Uses `flutter_lints` package
- Standard Dart/Flutter formatting
- Arabic comments and strings accepted

## Common Tasks

### Adding New Questions

1. Create JSON file in appropriate subject directory
2. Follow existing JSON structure (see examples in `lib/3mtwst/english/quistions.json`)
3. Add to `pubspec.yaml` assets if new file
4. Test with Python quiz script

### Adding New Subjects

1. Create new directory under `lib/` (e.g., `lib/new_subject/`)
2. Create quiz page similar to `english.dart`
3. Add navigation button in `splash_screen.dart` HomePage
4. Update assets in `pubspec.yaml`

### Modifying Quiz Behavior

- Question limit: 50 max (configurable in `_loadData()`)
- Auto-close durations: 3s correct, 5s wrong
- Scoring: Simple point accumulation

## File Organization

- `lib/*.dart` - Main app code
- `lib/3mtwst/` - 3rd grade intermediate level questions
- `lib/6ibtdaee/` - 6th grade questions
- `quiz/*.py` - Python utilities for question management
- `assets/` - Images and icons
- Platform-specific code in `android/`, `ios/`, etc.

## Dependencies

- `flutter_localizations` - For Arabic/English support
- `cupertino_icons` - Icon set
- `flutter_launcher_icons` - For app icons
- `flutter_lints` - Code quality

Focus on maintaining the educational purpose and Arabic language support when making changes.</content>
<parameter name="filePath">c:\Users\Acer\projects\test_ur_self\.github\copilot-instructions.md
