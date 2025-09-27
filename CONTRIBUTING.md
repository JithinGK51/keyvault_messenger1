# Contributing to KeyVault Messenger

Thank you for your interest in contributing to KeyVault Messenger! This document provides guidelines and information for contributors.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Contributing Guidelines](#contributing-guidelines)
- [Pull Request Process](#pull-request-process)
- [Issue Guidelines](#issue-guidelines)
- [Code Style](#code-style)
- [Testing](#testing)
- [Documentation](#documentation)

## 🤝 Code of Conduct

This project and everyone participating in it is governed by our commitment to providing a welcoming and inspiring community for all. By participating, you agree to uphold this code.

### Our Standards

- **Be respectful** and inclusive
- **Be collaborative** and constructive
- **Be patient** with newcomers
- **Be professional** in all interactions

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Git
- Android Studio or VS Code
- Basic knowledge of Flutter/Dart

### Fork and Clone

1. Fork the repository on GitHub
2. Clone your fork locally:
   ```bash
   git clone https://github.com/YOUR_USERNAME/keyvault_messenger1.git
   cd keyvault_messenger1
   ```

3. Add the upstream repository:
   ```bash
   git remote add upstream https://github.com/JithinGK51/keyvault_messenger1.git
   ```

## 🛠️ Development Setup

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Generate Code

```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 3. Run the App

```bash
# For development
flutter run

# For web development
flutter run -d chrome

# For specific device
flutter run -d <device_id>
```

### 4. Run Tests

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

## 📝 Contributing Guidelines

### Types of Contributions

We welcome several types of contributions:

- **Bug fixes**
- **New features**
- **Documentation improvements**
- **UI/UX enhancements**
- **Performance optimizations**
- **Test coverage improvements**

### Before You Start

1. **Check existing issues** to avoid duplicates
2. **Create an issue** for significant changes
3. **Discuss** your approach in the issue
4. **Wait for approval** before starting work

### Branch Naming

Use descriptive branch names:

```bash
# Feature branches
feature/add-dark-mode
feature/improve-search

# Bug fix branches
fix/memory-leak-in-chat
fix/import-export-error

# Documentation branches
docs/update-readme
docs/add-api-docs
```

## 🔄 Pull Request Process

### 1. Create a Branch

```bash
git checkout -b feature/your-feature-name
```

### 2. Make Your Changes

- Write clean, readable code
- Follow the existing code style
- Add tests for new functionality
- Update documentation as needed

### 3. Commit Your Changes

Use conventional commit messages:

```bash
# Format: type(scope): description
git commit -m "feat(ui): add dark mode toggle"
git commit -m "fix(storage): resolve data corruption issue"
git commit -m "docs(readme): update installation instructions"
```

**Commit Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### 4. Push Your Branch

```bash
git push origin feature/your-feature-name
```

### 5. Create Pull Request

1. Go to your fork on GitHub
2. Click "New Pull Request"
3. Fill out the PR template
4. Request review from maintainers

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Screenshots (if applicable)
Add screenshots here

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] Tests added/updated
```

## 🐛 Issue Guidelines

### Bug Reports

When reporting bugs, include:

1. **Clear title** describing the issue
2. **Detailed description** of the problem
3. **Steps to reproduce**
4. **Expected vs actual behavior**
5. **Environment details** (OS, Flutter version, device)
6. **Screenshots** if applicable
7. **Logs** if relevant

### Feature Requests

For new features, include:

1. **Clear title** describing the feature
2. **Detailed description** of the feature
3. **Use case** and benefits
4. **Proposed implementation** (if you have ideas)
5. **Screenshots/mockups** if applicable

## 🎨 Code Style

### Dart/Flutter Style

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter analyze` to check for issues
- Format code with `dart format`

### Naming Conventions

```dart
// Classes: PascalCase
class ChatMessageWidget extends StatelessWidget {}

// Variables and functions: camelCase
String userName = 'john_doe';
void sendMessage() {}

// Constants: camelCase
const String apiBaseUrl = 'https://api.example.com';

// Private members: underscore prefix
String _privateVariable = 'secret';
void _privateMethod() {}
```

### File Organization

```
lib/
├── models/          # Data models
├── screens/         # UI screens
├── widgets/         # Reusable widgets
├── services/        # Business logic
├── utils/           # Utilities
├── bloc/            # State management
└── main.dart        # Entry point
```

### Widget Structure

```dart
class MyWidget extends StatelessWidget {
  // 1. Constructor
  const MyWidget({
    super.key,
    required this.parameter,
  });

  // 2. Fields
  final String parameter;

  // 3. Build method
  @override
  Widget build(BuildContext context) {
    return Container(
      // Widget implementation
    );
  }

  // 4. Helper methods
  void _helperMethod() {}
}
```

## 🧪 Testing

### Unit Tests

- Test business logic in services
- Test utility functions
- Test model serialization
- Aim for >80% code coverage

### Widget Tests

- Test widget rendering
- Test user interactions
- Test state changes
- Mock dependencies

### Integration Tests

- Test complete user flows
- Test cross-screen navigation
- Test file operations
- Test import/export functionality

### Test Structure

```dart
// test/services/storage_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:keyvault_messenger/services/storage_service.dart';

void main() {
  group('StorageService', () {
    late StorageService storageService;

    setUp(() {
      storageService = StorageService();
    });

    test('should save shortcut key', () async {
      // Arrange
      final shortcutKey = ShortcutKey(
        id: 'test-id',
        name: 'Test Shortcut',
        description: 'Test Description',
      );

      // Act
      await storageService.saveShortcutKey(shortcutKey);

      // Assert
      final savedKey = await storageService.getShortcutKey('test-id');
      expect(savedKey, equals(shortcutKey));
    });
  });
}
```

## 📚 Documentation

### Code Documentation

- Add doc comments for public APIs
- Explain complex logic
- Include examples for utility functions

```dart
/// Saves a shortcut key to local storage.
/// 
/// This method stores the shortcut key in Hive database
/// and notifies listeners of the change.
/// 
/// Example:
/// ```dart
/// final shortcutKey = ShortcutKey(
///   id: 'unique-id',
///   name: 'My Shortcut',
///   description: 'Description here',
/// );
/// await storageService.saveShortcutKey(shortcutKey);
/// ```
/// 
/// Throws [StorageException] if saving fails.
Future<void> saveShortcutKey(ShortcutKey shortcutKey) async {
  // Implementation
}
```

### README Updates

- Update installation instructions
- Add new features to feature list
- Update screenshots
- Update dependencies

## 🔍 Code Review Process

### For Contributors

1. **Self-review** your code before submitting
2. **Run tests** and ensure they pass
3. **Check formatting** with `dart format`
4. **Update documentation** as needed
5. **Respond to feedback** promptly

### For Reviewers

1. **Check functionality** and test the changes
2. **Review code quality** and style
3. **Verify tests** are adequate
4. **Check documentation** updates
5. **Provide constructive feedback**

## 🚀 Release Process

### Version Numbering

We follow [Semantic Versioning](https://semver.org/):

- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

### Release Checklist

- [ ] All tests pass
- [ ] Documentation updated
- [ ] Version bumped
- [ ] CHANGELOG updated
- [ ] Release notes prepared

## 📞 Getting Help

- **GitHub Issues**: For bugs and feature requests
- **Discussions**: For questions and general discussion
- **Email**: [Your Email] for private matters

## 🙏 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- GitHub contributors page

Thank you for contributing to KeyVault Messenger! 🎉
