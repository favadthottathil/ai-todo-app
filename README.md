# AI Note Pad

A Flutter application for taking notes with AI-powered features like voice input and summarization.

## Features

- Create, edit, and delete notes
- Add tags to notes for organization
- Voice input for note creation (coming soon)
- AI-powered summarization (coming soon)
- Offline support with sync capabilities (coming soon)
- Beautiful Material Design 3 UI

## Project Structure

The project follows Clean Architecture principles with the following structure:

```
lib/
  ├── core/                     # Core functionality
  │   ├── di/                  # Dependency injection
  │   ├── error/               # Error handling
  │   ├── network/             # Network client
  │   └── utils/               # Utilities
  │
  └── features/                # Feature modules
      └── notes/               # Notes feature
          ├── data/            # Data layer
          │   ├── datasources/ # Data sources
          │   ├── models/      # Data models
          │   └── repositories/# Repository implementations
          ├── domain/          # Domain layer
          │   ├── entities/    # Business entities
          │   ├── repositories/# Repository interfaces
          │   └── usecases/    # Use cases
          └── presentation/    # Presentation layer
              ├── bloc/        # State management
              ├── pages/       # UI pages
              └── widgets/     # Reusable widgets
```

## Getting Started

1. Install Flutter by following the [official guide](https://flutter.dev/docs/get-started/install)
2. Clone this repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter pub run build_runner build` to generate code
5. Run the app with `flutter run`

## Dependencies

- `flutter_bloc`: State management
- `get_it` & `injectable`: Dependency injection
- `dio`: HTTP client
- `sqflite`: Local database
- `speech_to_text`: Voice input
- `flutter_markdown`: Markdown rendering
- `path_provider`: File system access
- `equatable`: Value equality

## Development

- Use `flutter pub run build_runner watch` during development to automatically generate code
- Follow the project's architecture pattern when adding new features
- Write tests for new functionality

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request
