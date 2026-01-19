# Setup & Development Guide

## Prerequisites

- **Flutter**: 3.10.0 or higher
- **Dart**: 3.0.0 or higher
- **Android Studio**: Latest version with Android SDK
- **Xcode**: Latest version (for iOS development)

## Initial Setup

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/diarystory.git
cd diarystory
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Code Generation (Required)
```bash
flutter pub run build_runner build
```

This generates:
- Drift database code
- Riverpod providers (optional with `riverpod_generator`)
- JSON serialization

For continuous development:
```bash
flutter pub run build_runner watch
```

### 4. Run the App

**Development Mode:**
```bash
flutter run
```

**Release Mode:**
```bash
flutter run --release
```

**Specific Device:**
```bash
flutter run -d <device-id>
```

## Development Workflow

### Adding New Packages

```bash
# Add regular dependency
flutter pub add package_name

# Add dev dependency
flutter pub add --dev package_name

# Then run code generation if needed
flutter pub run build_runner build
```

### Creating New Features

Follow this structure for new features:

```dart
features/
└── new_feature/
    ├── data/
    │   ├── models/
    │   ├── datasources/
    │   └── repositories/
    ├── domain/
    │   ├── entities/
    │   ├── repositories/
    │   └── usecases/
    └── presentation/
        ├── providers/
        ├── screens/
        └── widgets/
```

### Database Migrations

1. Update table definitions in `lib/config/database.dart`
2. Increment `schemaVersion` in `AppDatabase`
3. Add migration logic in `migration` getter:

```dart
@override
MigrationStrategy get migration {
  return MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Migration logic for version 2
        await m.addColumn(diaryEntries, diaryEntries.newColumn);
      }
    },
  );
}
```

4. Run `flutter pub run build_runner build`

## Testing

### Run All Tests
```bash
flutter test
```

### Run Specific Test File
```bash
flutter test test/encryption_service_test.dart
```

### Generate Coverage Report
```bash
flutter test --coverage
```

### View Coverage (on macOS/Linux)
```bash
lcov --list coverage/lcov.info
```

## Code Quality

### Format Code
```bash
dart format lib/ test/
```

### Analyze Code
```bash
dart analyze
```

### Fix Issues Automatically
```bash
dart fix --apply
```

## Building for Release

### Android

1. Update `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
    }
}
```

2. Build:
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS

1. Update `ios/Podfile` and `ios/Runner.xcodeproj`

2. Build:
```bash
flutter build ios --release
flutter build ipa --release
```

## Environment Configuration

### Create `.env` file (optional):
```env
DATABASE_NAME=diary_story
ENCRYPTION_KEY_LENGTH=256
PIN_LENGTH=4
```

Load with:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

await dotenv.load();
```

## Debugging

### Enable Debug Logging
```dart
import 'package:logger/logger.dart';

final logger = Logger();
logger.d('Debug message');
```

### Device Logging
```bash
flutter logs
```

### Verbose Logging
```bash
flutter run -v
```

## Performance Optimization

### Profile App
```bash
flutter run --profile
```

### Timeline View
```bash
flutter run --devtools
```

Then open DevTools -> Timeline tab

### Memory Analysis
```bash
flutter run
# Press 'M' in terminal
```

## Common Issues & Solutions

### Issue: Build Runner Errors
**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Database Migration Errors
**Solution:**
```bash
# Delete app and reinstall
flutter clean
flutter pub get
flutter run
```

### Issue: Biometric Authentication Not Working
**Solution:**
- Enable biometric in Android emulator settings
- Use real device for iOS testing
- Check manifest permissions

### Issue: Secure Storage Not Working
**Solution:**
- Clear app data
- Reinstall app
- Check KeyStore (Android) / Keychain (iOS)

## Git Workflow

### Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### Commit Changes
```bash
git add .
git commit -m "feat: add feature description"
```

### Push to Remote
```bash
git push origin feature/your-feature-name
```

### Create Pull Request
Push to GitHub and create PR

## Documentation

### Code Documentation
- Use triple-slash comments for public APIs
- Document parameters and return values
- Include usage examples when helpful

```dart
/// Creates a new diary entry.
/// 
/// [title] must not be empty
/// [content] should be valid JSON
/// 
/// Returns the created entry or throws [DiaryException]
/// 
/// Example:
/// ```dart
/// final entry = await createEntry(
///   title: 'My Day',
///   content: 'Today was great',
/// );
/// ```
Future<DiaryEntry> createEntry({
  required String title,
  required String content,
}) async {
  // implementation
}
```

### README Files
- Update ARCHITECTURE.md when making structural changes
- Update README.md with new features
- Keep CHANGELOG.md up to date

## Performance Tips

1. **Use `const` constructors**
2. **Implement `==` and `hashCode` for models**
3. **Use `autoDispose` for auto-cleanup**
4. **Lazy load data with pagination**
5. **Cache frequently accessed data**
6. **Use `RepaintBoundary` for expensive widgets**

## Security Best Practices

1. Never log sensitive data
2. Always encrypt stored data
3. Use `SecureStorage` for credentials
4. Validate all user inputs
5. Test with real biometric devices
6. Keep dependencies updated

## Deployment Checklist

- [ ] Code review completed
- [ ] All tests passing
- [ ] Code formatted and analyzed
- [ ] Version bumped (pubspec.yaml)
- [ ] Changelog updated
- [ ] README updated
- [ ] Documentation complete
- [ ] Performance optimized
- [ ] Security audit done
- [ ] Testing on real devices
- [ ] Release notes written
- [ ] Build artifacts created

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Drift Documentation](https://drift.simonbinder.eu)
- [Material Design 3](https://m3.material.io)

## Support

For issues or questions:
1. Check existing GitHub issues
2. Search Stack Overflow
3. Join Flutter Community Discord
4. Post on Flutter GitHub Discussions

---

**Last Updated**: January 2026
