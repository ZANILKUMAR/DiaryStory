# DiaryStory - Quick Reference Guide

## 🚀 Getting Started (5 minutes)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Generate Code
```bash
flutter pub run build_runner build
```

### 3. Run App
```bash
flutter run
```

### 4. Initial Setup
- Complete onboarding
- Create 4-digit PIN
- Start journaling!

---

## 📱 Screen Navigation

```
SplashScreen (2s)
    ↓
OnboardingScreen (optional, first launch only)
    ↓
LockScreen (PIN/Biometric)
    ↓
HomeScreen (main app)
    ├─→ HomeScreen (Home tab)
    ├─→ CalendarScreen (Calendar tab)
    ├─→ NewEntryScreen (Floating button)
    ├─→ MoodAnalyticsScreen (Analytics)
    ├─→ GratitudeScreen (Gratitude)
    ├─→ MemoryCapsuleScreen (Capsules)
    ├─→ SettingsScreen (Settings)
    └─→ BackupRestoreScreen (Backup)
```

---

## 🔑 Key Providers

### Authentication
```dart
// Watch auth state
final authState = ref.watch(authProvider);

// Setup PIN
await ref.read(authProvider.notifier).setupPin('1234');

// Authenticate
final isValid = await ref.read(authProvider.notifier)
    .authenticateWithPin('1234');
```

### Diary Entries
```dart
// Get today's entries
final entries = ref.watch(diaryEntriesByDateProvider(DateTime.now()));

// Get all entries
final allEntries = ref.watch(diaryEntriesProvider);

// Search
final results = ref.watch(searchDiaryEntriesProvider('query'));

// Create entry
ref.read(createDiaryEntryProvider(entryData));
```

### Theme
```dart
// Change theme
ref.read(themeTypeProvider.notifier).state = ThemeType.pastel;

// Watch current theme
final theme = ref.watch(appThemeProvider);
```

### Mood Analytics
```dart
// Get mood data
final moodData = ref.watch(moodAnalyticsProvider(
  DateRange(start: startDate, end: endDate),
));
```

---

## 🔐 Security Quick Reference

### PIN Management
```dart
// Hash PIN
final hash = EncryptionService.hashPin('1234');

// Verify PIN
final isValid = EncryptionService.verifyPin('1234', hash);
```

### Encryption
```dart
// Encrypt content
final encrypted = EncryptionService.encryptContent(content, null);

// Decrypt content
final decrypted = EncryptionService.decryptContent(encrypted, null);
```

### Biometric
```dart
// Check availability
final available = await BiometricService.isBiometricAvailable();

// Authenticate
final authenticated = await BiometricService.authenticate();

// Save preference
await BiometricService.saveBiometricPreference(true);
```

---

## 📊 Mood System

### Available Moods
```dart
MoodPresets.all  // List of 12 moods

// Each mood has:
// - emoji: String (emoji representation)
// - label: String (e.g., "Happy")
// - intensity: int (1-10 scale)
```

### Get Mood
```dart
final mood = MoodPresets.getMoodByLabel('Happy');
// Returns: Mood(emoji: '😄', label: 'Happy', intensity: 9)
```

---

## 📁 Database Operations

### Insert Entry
```dart
await database.insertDiaryEntry(DiaryEntriesCompanion(
  id: Value('unique-id'),
  title: Value('My Day'),
  content: Value(jsonEncode(content)),
  dateTime: Value(DateTime.now()),
  mood: Value(jsonEncode(mood.toJson())),
  tags: Value(jsonEncode(['tag1', 'tag2'])),
  createdAt: Value(DateTime.now()),
  updatedAt: Value(DateTime.now()),
));
```

### Query Entries
```dart
// By date
final entries = await database.getDiaryEntriesForDate(date);

// All entries
final all = await database.getAllDiaryEntries();

// Search
final results = await database.searchDiaryEntries('query');

// Delete (soft delete)
await database.deleteDiaryEntry('entry-id');
```

### Settings
```dart
// Save setting
await database.saveSetting('key', 'value');

// Get setting
final value = await database.getSetting('key');
```

---

## 🎨 Theme Selection

```dart
// Available themes
ThemeType.light      // Blue accents
ThemeType.dark       // Dark theme
ThemeType.pastel     // Soft colors
ThemeType.nature     // Green theme
ThemeType.neon       // Vibrant colors
```

---

## 🧪 Testing

### Run Tests
```bash
flutter test                    # All tests
flutter test test/file.dart     # Specific file
flutter test --coverage         # With coverage
```

### Test Structure
```dart
void main() {
  group('Feature Name', () {
    test('Test description', () {
      // Test code
    });
  });
}
```

---

## 📝 Common Tasks

### Add New Entry
1. Tap floating action button
2. Enter title
3. Write content in rich editor
4. Select mood
5. Add tags
6. Save entry

### Search Entries
1. Tap search icon (home screen)
2. Enter search query
3. View filtered results

### View Analytics
1. Navigate to Mood Analytics screen
2. Select time period (week/month/year)
3. View mood trends and distribution

### Backup Data
1. Go to Settings → Backup & Restore
2. Tap "Create Backup"
3. View last backup time

### Export to PDF
1. Go to Settings → Backup & Restore
2. Tap "Export to PDF"
3. Share or save file

---

## ⚠️ Important Notes

### Security
- Never share your PIN
- Back up important entries regularly
- Biometric data is stored securely on device
- All data is encrypted before storage

### Performance
- Search may be slow with large datasets
- Optimize theme changes infrequently
- Backup large data before major updates

### Data Loss
- Deleted entries can be recovered from backup
- Memory capsules cannot be opened early
- Clear app data will delete all local data

---

## 🐛 Troubleshooting

### App Won't Start
```bash
flutter clean
flutter pub get
flutter pub run build_runner build
flutter run
```

### Database Errors
- Clear app data
- Reinstall app
- Check database permissions

### Biometric Not Working
- Check device settings
- Reinstall app
- Use real device (not emulator)

### Slow Performance
- Reduce number of entries displayed
- Close other apps
- Clear cache

---

## 📚 File Locations

### Key Files
- Entry point: `lib/main.dart`
- Database: `lib/config/database.dart`
- Auth logic: `lib/features/auth/presentation/providers/auth_provider.dart`
- Screens: `lib/features/*/presentation/screens/`
- Providers: `lib/features/*/presentation/providers/`

### Documentation
- Overview: `README.md`
- Architecture: `ARCHITECTURE.md`
- Setup: `SETUP.md`
- API: `API.md`
- Changes: `CHANGELOG.md`

---

## 🔄 Development Workflow

### 1. Update Code
```bash
# Edit files in lib/
```

### 2. Generate Code (if needed)
```bash
flutter pub run build_runner build
```

### 3. Run App
```bash
flutter run -v  # with verbose logging
```

### 4. Test Changes
```bash
flutter test
```

### 5. Format Code
```bash
dart format lib/ test/
```

---

## 📦 Deployment

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
flutter build ipa --release
```

---

## ✅ Checklist for New Features

- [ ] Create new file in appropriate feature folder
- [ ] Implement with null safety
- [ ] Add documentation comments
- [ ] Create unit tests
- [ ] Run code generation if needed
- [ ] Test locally
- [ ] Update documentation
- [ ] Format code

---

## 🎓 Learning Resources

- [Flutter Documentation](https://flutter.dev)
- [Riverpod Guide](https://riverpod.dev)
- [Drift Documentation](https://drift.simonbinder.eu)
- [Material Design 3](https://m3.material.io)

---

**Last Updated**: January 19, 2026
