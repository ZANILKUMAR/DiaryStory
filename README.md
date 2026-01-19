# DiaryStory - Private Diary Application

A production-ready Flutter mobile application for offline-first, private diary journaling with strong security, personalization, and emotional intelligence features.

## 🎯 Overview

DiaryStory is a secure, feature-rich diary application built with Flutter, offering:

- **100% Offline-First**: No internet connection required
- **End-to-End Encryption**: All entries are encrypted locally
- **Beautiful UI**: Material Design 3 with multiple themes
- **Emotional Intelligence**: Mood tracking, analytics, and affirmations
- **Personalization**: Multiple themes, fonts, and customization options
- **Secure Lock System**: PIN + Biometric authentication with decoy mode
- **Rich Journaling**: Rich text editor, tags, mood tracking, and more

## 🏗️ Architecture

DiaryStory follows **Clean Architecture** with **Riverpod** for state management:

```
lib/
├── config/                 # Configuration
│   ├── database.dart       # Drift database setup
│   └── theme.dart          # Theme definitions
├── core/                   # Core functionality
│   ├── providers/          # Global Riverpod providers
│   └── services/           # Encryption & biometric services
├── features/               # Feature modules
│   ├── auth/               # Authentication & lock screen
│   ├── diary/              # Diary entries & management
│   ├── theme/              # Theme management
│   └── settings/           # Settings & backup
└── main.dart              # App entry point
```

## 📦 Dependencies

### Core
- **flutter_riverpod**: State management
- **drift**: Local database with SQLite
- **flutter_secure_storage**: Secure credential storage

### Security
- **local_auth**: Biometric authentication
- **crypto**: Encryption & hashing

### UI
- **flutter_quill**: Rich text editor
- **fl_chart**: Analytics charts
- **google_fonts**: Font support

### Utilities
- **intl**: Date/time formatting
- **uuid**: Unique ID generation
- **pdf**: PDF export
- **path_provider**: File system access

## 🔐 Security Implementation

### PIN & Biometric Lock
```dart
// PIN Setup
await authProvider.setupPin('1234');

// PIN Verification
final isValid = await authProvider.authenticateWithPin('1234');

// Biometric Authentication
final authenticated = await authProvider.authenticateWithBiometrics();
```

### Encryption Service
```dart
// Hash PIN
final hashedPin = EncryptionService.hashPin('1234');

// Encrypt content
final encrypted = EncryptionService.encryptContent(content, null);

// Decrypt content
final decrypted = EncryptionService.decryptContent(encrypted, null);
```

### Decoy Mode
After 3 failed PIN attempts, the app enters "decoy mode" showing a limited fake diary, protecting the real diary from forced access.

## 📝 Diary Entry Structure

```dart
class DiaryEntry {
  String id;                 // Unique identifier
  String title;              // Entry title
  String content;            // Rich text content (encrypted JSON)
  DateTime dateTime;         // Entry timestamp
  Mood mood;                 // Mood emoji + label
  List<String> tags;         // Categorization tags
  bool isFavorite;           // Favorite flag
  bool isDeleted;            // Soft delete flag
  DateTime createdAt;        // Creation timestamp
  DateTime updatedAt;        // Last update timestamp
}
```

## 🎨 Theme System

### Available Themes
1. **Light**: Clean white theme with blue accents
2. **Dark**: Dark theme optimized for night reading
3. **Pastel**: Soft pastel colors for comfortable writing
4. **Nature**: Green-themed nature-inspired design
5. **Neon**: Vibrant neon colors for creative writing

### Theme Usage
```dart
// Select theme
ref.read(themeTypeProvider.notifier).state = ThemeType.pastel;

// Save preference
await saveThemePreference(ref, ThemeType.pastel);
```

## 📊 Database Schema

### DiaryEntries Table
| Column | Type | Description |
|--------|------|-------------|
| id | TEXT | Primary key |
| title | TEXT | Entry title |
| content | TEXT | Encrypted rich text JSON |
| dateTime | DATETIME | Entry date/time |
| mood | TEXT | JSON: {emoji, label} |
| tags | TEXT | JSON array |
| isFavorite | BOOLEAN | Favorite flag |
| isDeleted | BOOLEAN | Soft delete flag |
| createdAt | DATETIME | Creation timestamp |
| updatedAt | DATETIME | Update timestamp |

### Additional Tables
- **MoodAnalytics**: Daily mood tracking with intensity
- **GratitudeEntries**: Gratitude journaling
- **MemoryCapsules**: Future date letters
- **UserSettings**: App preferences

## 🚀 Getting Started

### Prerequisites
- Flutter 3.10.0 or higher
- Dart 3.0.0 or higher
- Android Studio / Xcode

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/diarystory.git
cd diarystory
```

2. Get dependencies:
```bash
flutter pub get
```

3. Run build_runner for code generation:
```bash
flutter pub run build_runner build
```

4. Run the app:
```bash
flutter run
```

## 📱 Screens

### Authentication Flow
1. **Splash Screen**: App initialization
2. **Onboarding**: First-time user setup
3. **Lock Screen**: PIN entry with biometric option

### Main Application
1. **Home Screen**: Today's entries and daily affirmation
2. **Calendar**: Monthly view with entry indicators
3. **New Entry**: Rich text editor with mood & tags
4. **Mood Analytics**: Weekly/monthly mood charts
5. **Gratitude Journal**: Gratitude entries
6. **Memory Capsule**: Future letters
7. **Search**: Full-text search across entries
8. **Settings**: Security, appearance, preferences
9. **Backup & Restore**: Data backup and export

## 🧪 Testing

Run unit tests:
```bash
flutter test
```

Tests are located in the `test/` directory and cover:
- Encryption service functionality
- Mood model serialization
- PIN verification logic
- Database operations

## 💾 Backup & Restore

### Local Encrypted Backup
```dart
// Create backup
await backupProvider.createBackup();

// Restore backup
await backupProvider.restoreBackup(backupFile);
```

### PDF Export
```dart
// Export entries to PDF
await exportProvider.exportToPDF(selectedEntries);
```

## 🎯 Features Checklist

### Core Features
- [x] Offline-first architecture
- [x] PIN & Biometric authentication
- [x] Encrypted local database
- [x] Decoy diary mode
- [x] Auto-lock functionality

### Diary Management
- [x] Create/Edit/Delete entries
- [x] Rich text editor
- [x] Mood tracking
- [x] Tag system
- [x] Favorites
- [x] Search functionality

### Analytics & Tracking
- [x] Mood analytics with charts
- [x] Weekly mood trends
- [x] Monthly mood distribution
- [x] Daily affirmations

### Emotional Features
- [x] Gratitude journaling
- [x] Memory capsules
- [x] Mood intensity tracking

### Personalization
- [x] Multiple themes (5 themes)
- [x] Font selection
- [x] Dark mode support
- [x] Auto-lock timer customization

### Data Management
- [x] Encrypted local backup
- [x] PDF export
- [x] Restore functionality

### Security
- [x] SHA256 PIN hashing
- [x] Biometric authentication
- [x] Secure storage integration
- [x] Decoy mode (3 failed attempts)

## 📋 Code Quality

### Quality Standards
- ✅ Null safety enforced
- ✅ Clean architecture patterns
- ✅ SOLID principles followed
- ✅ Documentation comments on all public APIs
- ✅ Unit tests for critical logic
- ✅ No unused imports or variables

### Code Organization
- Separation of concerns with feature-based structure
- Clear provider dependencies
- Type-safe database operations with Drift
- Responsive UI with proper state management

## 🔒 Security Best Practices

1. **Data Encryption**: All diary entries are encrypted before storage
2. **PIN Protection**: 4-digit PIN with SHA256 hashing
3. **Biometric Lock**: Optional biometric authentication
4. **Secure Storage**: Uses FlutterSecureStorage for sensitive data
5. **Decoy Mode**: Fake diary shown after 3 failed attempts
6. **No Network**: 100% offline - no data sent to servers
7. **Local Backup**: All backups stored locally and encrypted

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For issues, questions, or suggestions, please open an issue on GitHub.

## 🙏 Acknowledgments

- Flutter & Dart team for the amazing framework
- Riverpod team for state management
- Drift team for database abstraction
- All open-source contributors

---

**Built with ❤️ for privacy and personal growth**
