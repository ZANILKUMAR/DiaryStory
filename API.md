# API Documentation

## Table of Contents
1. [Authentication](#authentication)
2. [Diary Management](#diary-management)
3. [Mood Tracking](#mood-tracking)
4. [Gratitude & Capsules](#gratitude--capsules)
5. [Settings & Preferences](#settings--preferences)
6. [Database](#database)

---

## Authentication

### AuthNotifier

Core authentication service handling PIN and biometric authentication.

#### Methods

##### `setupPin(String pin)`
Sets up a new PIN for app lock.

```dart
final success = await authProvider.notifier.setupPin('1234');
```

**Parameters:**
- `pin`: 4-digit PIN code

**Returns:** `Future<bool>` - True if PIN set successfully

**Throws:** None

---

##### `authenticateWithPin(String pin)`
Verifies PIN for app unlock.

```dart
final isValid = await authProvider.notifier.authenticateWithPin('1234');
```

**Parameters:**
- `pin`: 4-digit PIN to verify

**Returns:** `Future<bool>` - True if PIN is correct

---

##### `authenticateWithBiometrics()`
Authenticates using biometric (fingerprint/face).

```dart
final authenticated = await authProvider.notifier.authenticateWithBiometrics();
```

**Returns:** `Future<bool>` - True if biometric successful

---

##### `changePin(String oldPin, String newPin)`
Changes user's PIN.

```dart
final success = await authProvider.notifier.changePin('1234', '5678');
```

**Parameters:**
- `oldPin`: Current PIN for verification
- `newPin`: New PIN code

**Returns:** `Future<bool>` - True if PIN changed successfully

---

##### `enableBiometric()`
Enables biometric authentication.

```dart
await authProvider.notifier.enableBiometric();
```

---

##### `disableBiometric()`
Disables biometric authentication.

```dart
await authProvider.notifier.disableBiometric();
```

---

##### `updateLastActivity()`
Updates last activity timestamp for auto-lock.

```dart
authProvider.notifier.updateLastActivity();
```

---

##### `lock()`
Locks the app.

```dart
authProvider.notifier.lock();
```

---

##### `unlock()`
Unlocks the app.

```dart
authProvider.notifier.unlock();
```

---

## Diary Management

### AppDatabase

SQLite database management via Drift.

#### Methods

##### `insertDiaryEntry(DiaryEntriesCompanion entry)`
Creates or updates a diary entry.

```dart
await database.insertDiaryEntry(DiaryEntriesCompanion(
  id: Value('unique-id'),
  title: Value('My Day'),
  content: Value('Entry content'),
  dateTime: Value(DateTime.now()),
  mood: Value('😊'),
  tags: Value('["work", "personal"]'),
  createdAt: Value(DateTime.now()),
  updatedAt: Value(DateTime.now()),
));
```

---

##### `getDiaryEntriesForDate(DateTime date)`
Retrieves all entries for a specific date.

```dart
final entries = await database.getDiaryEntriesForDate(DateTime.now());
```

**Parameters:**
- `date`: Target date

**Returns:** `Future<List<DiaryEntry>>` - Entries for that date

---

##### `searchDiaryEntries(String query)`
Searches entries by title or content.

```dart
final results = await database.searchDiaryEntries('vacation');
```

**Parameters:**
- `query`: Search term

**Returns:** `Future<List<DiaryEntry>>` - Matching entries

---

##### `getAllDiaryEntries()`
Retrieves all non-deleted entries.

```dart
final entries = await database.getAllDiaryEntries();
```

**Returns:** `Future<List<DiaryEntry>>` - All entries

---

##### `deleteDiaryEntry(String id)`
Soft-deletes an entry (marked as deleted, not removed).

```dart
await database.deleteDiaryEntry('entry-id');
```

**Parameters:**
- `id`: Entry ID

---

## Mood Tracking

### Mood Model

```dart
class Mood {
  final String emoji;      // e.g., '😊'
  final String label;      // e.g., 'Happy'
  final int intensity;     // 1-10 scale
}
```

### MoodPresets

Predefined mood options.

#### Properties

##### `static const List<Mood> all`
All available moods (12 total).

#### Methods

##### `static Mood getMoodByLabel(String label)`
Gets mood by label name.

```dart
final mood = MoodPresets.getMoodByLabel('Happy');
// Returns: Mood(emoji: '😄', label: 'Happy', intensity: 9)
```

**Parameters:**
- `label`: Mood label (case-insensitive)

**Returns:** `Mood` - Matching mood or first default

---

### Mood Analytics

#### Methods

##### `getMoodAnalyticsForPeriod(DateTime start, DateTime end)`
Retrieves mood analytics for a date range.

```dart
final analytics = await database.getMoodAnalyticsForPeriod(
  DateTime.now().subtract(Duration(days: 7)),
  DateTime.now(),
);
```

**Parameters:**
- `start`: Start date
- `end`: End date

**Returns:** `Future<List<MoodAnalytic>>` - Analytics data

---

## Gratitude & Capsules

### Gratitude Entries

#### Methods

##### `insertGratitudeEntry(GratitudeEntriesCompanion entry)`
Creates a new gratitude entry.

```dart
await database.insertGratitudeEntry(GratitudeEntriesCompanion(
  id: Value('id'),
  date: Value(DateTime.now()),
  gratitudes: Value('["item1", "item2"]'),
  createdAt: Value(DateTime.now()),
));
```

---

##### `getGratitudeEntries()`
Retrieves all gratitude entries.

```dart
final entries = await database.getGratitudeEntries();
```

**Returns:** `Future<List<GratitudeEntry>>` - All gratitude entries

---

### Memory Capsules

#### Methods

##### `insertMemoryCapsule(MemoryCapsulesCompanion capsule)`
Creates a new memory capsule.

```dart
await database.insertMemoryCapsule(MemoryCapsulesCompanion(
  id: Value('id'),
  title: Value('Letter to Future Self'),
  content: Value('Your message'),
  writeDate: Value(DateTime.now()),
  openDate: Value(DateTime.now().add(Duration(days: 365))),
  createdAt: Value(DateTime.now()),
));
```

---

##### `getUnopeneodMemoryCapsules()`
Retrieves memory capsules ready to open.

```dart
final capsules = await database.getUnopeneodMemoryCapsules();
```

**Returns:** `Future<List<MemoryCapsule>>` - Unopened capsules past their open date

---

## Settings & Preferences

### User Settings

#### Methods

##### `saveSetting(String key, String value)`
Saves a user preference.

```dart
await database.saveSetting('theme_type', 'pastel');
```

**Parameters:**
- `key`: Setting key
- `value`: Setting value

---

##### `getSetting(String key)`
Retrieves a user preference.

```dart
final theme = await database.getSetting('theme_type');
```

**Parameters:**
- `key`: Setting key

**Returns:** `Future<String?>` - Setting value or null

---

### Theme Management

```dart
// Select theme
ref.read(themeTypeProvider.notifier).state = ThemeType.pastel;

// Get current theme
final currentTheme = ref.watch(themeTypeProvider);
```

---

## Encryption Service

### EncryptionService

Static utility for encryption operations.

#### Methods

##### `static String hashPin(String pin)`
Hashes a PIN for secure storage.

```dart
final hash = EncryptionService.hashPin('1234');
```

**Parameters:**
- `pin`: PIN to hash

**Returns:** `String` - SHA256 hash

---

##### `static bool verifyPin(String pin, String hash)`
Verifies a PIN against its hash.

```dart
final isValid = EncryptionService.verifyPin('1234', hashedPin);
```

**Parameters:**
- `pin`: PIN to verify
- `hash`: Stored hash

**Returns:** `bool` - True if PIN matches hash

---

##### `static String encryptContent(String content, String? customKey)`
Encrypts diary content.

```dart
final encrypted = EncryptionService.encryptContent(content, customKey);
```

**Parameters:**
- `content`: Content to encrypt
- `customKey`: Optional custom encryption key

**Returns:** `String` - Encrypted content

---

##### `static String? decryptContent(String encrypted, String? customKey)`
Decrypts encrypted content.

```dart
final decrypted = EncryptionService.decryptContent(encrypted, customKey);
```

**Parameters:**
- `encrypted`: Encrypted content
- `customKey`: Encryption key used

**Returns:** `String?` - Decrypted content or null if invalid

---

## Database

### Tables

#### DiaryEntries
```sql
CREATE TABLE diary_entries (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  date_time DATETIME NOT NULL,
  mood TEXT NOT NULL,
  tags TEXT NOT NULL,
  is_favorite BOOLEAN DEFAULT 0,
  is_deleted BOOLEAN DEFAULT 0,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  encryption_key TEXT
)
```

#### MoodAnalytics
```sql
CREATE TABLE mood_analytics (
  id TEXT PRIMARY KEY,
  date DATETIME NOT NULL,
  mood TEXT NOT NULL,
  intensity INTEGER NOT NULL
)
```

#### GratitudeEntries
```sql
CREATE TABLE gratitude_entries (
  id TEXT PRIMARY KEY,
  date DATETIME NOT NULL,
  gratitudes TEXT NOT NULL,
  created_at DATETIME NOT NULL
)
```

#### MemoryCapsules
```sql
CREATE TABLE memory_capsules (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  write_date DATETIME NOT NULL,
  open_date DATETIME NOT NULL,
  is_opened BOOLEAN DEFAULT 0,
  created_at DATETIME NOT NULL
)
```

#### UserSettings
```sql
CREATE TABLE user_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)
```

---

## Error Handling

### Common Exceptions

```dart
// Database operations
try {
  await database.insertDiaryEntry(entry);
} catch (e) {
  print('Database error: $e');
}

// Authentication
try {
  await authProvider.notifier.authenticateWithPin('1234');
} catch (e) {
  print('Auth error: $e');
}

// Encryption
try {
  final encrypted = EncryptionService.encryptContent(content, null);
} catch (e) {
  print('Encryption error: $e');
}
```

---

## Examples

### Complete Diary Entry Creation

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

// In your widget
final ref = useRef();

// Create entry
final entryData = DiaryEntryData(
  title: 'My Great Day',
  content: 'Today was amazing!',
  dateTime: DateTime.now(),
  mood: const Mood(emoji: '😊', label: 'Happy', intensity: 9),
  tags: ['Great Day', 'Personal'],
);

ref.read(createDiaryEntryProvider(entryData));
```

### Mood Analytics

```dart
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';

// Get mood data for the past week
final moodData = ref.watch(
  moodAnalyticsProvider(
    DateRange(
      start: DateTime.now().subtract(Duration(days: 7)),
      end: DateTime.now(),
    ),
  ),
);

moodData.when(
  data: (data) => print('Average mood: ${data.length} entries'),
  loading: () => print('Loading...'),
  error: (err, stack) => print('Error: $err'),
);
```

---

**Last Updated**: January 19, 2026
