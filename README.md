
# ReemShelf 📚

Your next chapter starts here.

ReemShelf is a modern reading companion designed to help book lovers discover books, organize their personal libraries, and track their reading progress.

## Features

- Discover and search for books using the Open Library API.
- Explore featured books and personalized recommendations.
- View detailed book information and cover images.
- Build and manage a personal library.
- Organize books by reading status.
- Track reading progress and completed books.
- View reading statistics.
- Save library data locally.
- Switch between light and dark themes.
- Enjoy a responsive interface across mobile, tablet, and desktop.

## Technologies Used

- Flutter
- Dart
- Provider
- Open Library API
- Shared Preferences
- Google Fonts
- Cached Network Image
- FL Chart

## Supported Platforms

- Web
- Android

## Getting Started

Make sure Flutter is installed on your device.

Install the project dependencies:

```bash
flutter pub get
```

Run the application on Chrome:

```bash
flutter run -d chrome
```

## Production Builds

Build the web application:

```bash
flutter build web --release
```

Build the Android APK:

```bash
flutter build apk --release
```

## Testing

The project includes six unit tests covering:

- JSON parsing
- Missing data handling
- Multiple authors
- Cover URL generation
- Missing cover handling
- JSON serialization

Run the tests:

```bash
flutter test
```

## Project Structure

```text
lib/
├── models/
├── providers/
├── screens/
├── services/
├── theme/
├── widgets/
└── main.dart

test/
└── book_test.dart
```

## Version

1.0.0

## Special Acknowledgment

Special thanks to Reem for her guidance, encouragement,
and support throughout this project.

---

Made with passion, gratitude, and a love for reading. ❤️
