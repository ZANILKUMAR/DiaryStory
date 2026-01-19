# Architecture Guide

## Clean Architecture Pattern

DiaryStory follows **Clean Architecture** principles with clear separation of concerns:

```
┌─────────────────────────────────────────┐
│      Presentation Layer (UI)            │
│  ├─ Screens                             │
│  ├─ Widgets                             │
│  └─ Providers (Riverpod State)          │
├─────────────────────────────────────────┤
│      Domain Layer (Business Logic)      │
│  ├─ Entities                            │
│  ├─ Repositories (Interfaces)           │
│  └─ Use Cases                           │
├─────────────────────────────────────────┤
│      Data Layer (Data Sources)          │
│  ├─ Models (Data Transfer Objects)      │
│  ├─ Data Sources (Local/Remote)         │
│  ├─ Repositories (Implementation)       │
│  └─ Cache                               │
├─────────────────────────────────────────┤
│      Infrastructure Layer               │
│  ├─ Database (Drift/SQLite)             │
│  ├─ Encryption (Crypto)                 │
│  ├─ Secure Storage                      │
│  └─ Services                            │
└─────────────────────────────────────────┘
```

## Riverpod State Management

### Provider Types Used

#### 1. StateProvider
For simple mutable state:
```dart
final themeTypeProvider = StateProvider<ThemeType>((ref) {
  return ThemeType.light;
});
```

#### 2. FutureProvider
For async operations:
```dart
final diaryEntriesByDateProvider = FutureProvider.autoDispose
    .family<List<DiaryEntry>, DateTime>((ref, date) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getDiaryEntriesForDate(date);
});
```

#### 3. StateNotifierProvider
For complex state logic:
```dart
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
```

## Database Layer (Drift)

### Entity Definition
Entities are defined as Drift tables:
```dart
class DiaryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  DateTimeColumn get dateTime => dateTime()();
  // ... other columns
}
```

### Database Access
```dart
@DriftDatabase(tables: [DiaryEntries, MoodAnalytics, ...])
class AppDatabase extends _$AppDatabase {
  Future<void> insertDiaryEntry(DiaryEntriesCompanion entry) async {
    await into(diaryEntries).insert(entry);
  }
}
```

## Security Layer

### PIN Hashing
```dart
// Server stores SHA256 hash only
final hashedPin = EncryptionService.hashPin('1234');
```

### Content Encryption
```dart
// Entries encrypted before database storage
final encrypted = EncryptionService.encryptContent(content, key);
```

### Biometric Integration
```dart
// Optional biometric verification
final isAuthenticated = await BiometricService.authenticate();
```

## Feature Structure

Each feature follows this structure:

```
features/
├── feature_name/
│   ├── data/
│   │   ├── models/           # DTO models
│   │   ├── datasources/       # Data sources
│   │   └── repositories/      # Repository implementations
│   ├── domain/
│   │   ├── entities/          # Core business entities
│   │   ├── repositories/      # Repository interfaces
│   │   └── usecases/          # Business logic
│   └── presentation/
│       ├── providers/         # Riverpod providers
│       ├── screens/           # UI screens
│       └── widgets/           # Reusable widgets
```

## Dependency Injection

All dependencies are managed through Riverpod providers:

```dart
// Override providers in tests
testWidgets('test', (WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(mockDatabase),
      ],
      child: const App(),
    ),
  );
});
```

## Testing Strategy

### Unit Tests
- Encryption service
- Mood model serialization
- Database operations

### Widget Tests
- Screen rendering
- User interactions
- State updates

### Integration Tests
- Complete user flows
- Authentication flow
- Data persistence

## Performance Considerations

### Database Optimization
- Indexed queries on frequently accessed fields
- Lazy loading with pagination
- Soft deletes to preserve data integrity

### Memory Management
- Riverpod `autoDispose` for cleanup
- Stream cancellation
- Widget disposal

### UI Performance
- Lazy-load list items
- Image caching
- Debounced search

## Error Handling

### Try-Catch Pattern
```dart
try {
  await operation();
} catch (e, stackTrace) {
  logger.e('Operation failed', error: e, stackTrace: stackTrace);
  // Show user-friendly error
}
```

### Riverpod Error Handling
```dart
ref.watch(provider).when(
  data: (data) => Text(data),
  loading: () => CircularProgressIndicator(),
  error: (err, stack) => Text('Error: $err'),
);
```

## Best Practices

### 1. Use Final for Immutability
```dart
final entry = DiaryEntryEntity(...);
```

### 2. Null Safety
```dart
String? nullableString;
String nonNullString = 'value';
```

### 3. Documentation Comments
```dart
/// Creates a new diary entry with encryption.
/// 
/// Returns true if successful, false otherwise.
Future<bool> createEntry(DiaryEntry entry) async {
  // implementation
}
```

### 4. Dependency Injection
```dart
class Repository {
  final AppDatabase _database;
  Repository(this._database);
}
```

### 5. Type Safety
```dart
// Good
final mood = MoodPresets.getMoodByLabel('Happy');

// Avoid
final mood = moodList[0];
```

## Future Enhancements

1. **Cloud Sync**: Optional encrypted cloud backup
2. **Advanced Search**: Full-text search with filters
3. **Sharing**: Secure sharing with other users
4. **Templates**: Entry templates for guided journaling
5. **AI Insights**: Mood patterns and suggestions
6. **Voice Entries**: Speech-to-text diary entries
7. **Collaborative**: Family/group journaling features

---

**Last Updated**: January 2026
