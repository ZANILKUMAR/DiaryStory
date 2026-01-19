# Changelog

All notable changes to DiaryStory will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-19

### Added

#### Core Features
- Complete offline-first architecture with local SQLite database
- End-to-end encryption for all diary entries
- PIN-based (4-digit) app lock with biometric authentication option
- Decoy mode activation after 3 failed PIN attempts
- Auto-lock functionality with customizable inactivity timeout

#### Diary Management
- Create, read, update, and delete diary entries
- Rich text editor with formatting support (via flutter_quill)
- Mood tracking with 12 preset emotions
- Tag system for organizing entries
- Favorite entries marking
- Full-text search across entries

#### Analytics & Insights
- Mood tracking with weekly and monthly analytics
- Mood trend visualization with line charts
- Mood distribution pie charts
- Daily affirmations
- Mood intensity tracking (1-10 scale)

#### Emotional Features
- Gratitude journaling
- Memory capsules (letters to future self)
- Date-based capsule opening
- Affirmation of the day

#### Personalization
- 5 theme options:
  - Light (blue accents)
  - Dark (optimized for night)
  - Pastel (soft colors)
  - Nature (green theme)
  - Neon (vibrant colors)
- Font selection (Poppins, Merriweather, Roboto)
- Material Design 3 support
- System-aware dark mode

#### Data Management
- Local encrypted backup creation
- Encrypted backup restoration
- PDF export of entries
- Encrypted storage in secure storage
- Database versioning and migrations

#### User Interface
- 10+ unique screens
- Bottom navigation for main sections
- Responsive design for various screen sizes
- Smooth transitions and animations
- Material 3 components throughout

#### Security
- SHA256 PIN hashing
- Biometric authentication integration
- Secure credential storage
- Content encryption before database storage
- Decoy diary mode

#### Architecture
- Clean Architecture pattern
- Riverpod state management
- Drift database abstraction
- Feature-based folder structure
- Dependency injection via providers

#### Testing
- Unit tests for encryption service
- Unit tests for mood model
- Mock implementations for testing
- Code generation via build_runner

#### Documentation
- Comprehensive README
- Architecture guide
- Setup and development guide
- API documentation (this file)
- Code comments and documentation

### Technical Details
- Flutter: 3.10.0+
- Dart: 3.0.0+
- Null Safety: Fully enabled
- Material Design 3: Enabled
- Platform Support: Android, iOS, Web (web support pending)

### Known Limitations
- Web platform not fully tested
- Cloud backup not implemented (local only)
- No cloud sync between devices
- No user account system

### Future Roadmap
- [ ] Cloud backup integration
- [ ] Cross-device sync
- [ ] Advanced search filters
- [ ] AI-powered mood insights
- [ ] Voice-to-text entries
- [ ] Collaborative journaling
- [ ] Sharing with encryption
- [ ] Entry templates
- [ ] Habit tracking
- [ ] Writing statistics

---

## Versioning

- **1.0.0**: Initial release with core features
- **1.1.0**: (Future) Cloud backup support
- **1.2.0**: (Future) Advanced analytics
- **2.0.0**: (Future) Major feature additions

---

## Migration Guide

### Upgrading from Previous Versions

No upgrades available yet as this is the initial release.

### Database Migrations

Database version 1 is the initial schema. Future versions will include migration paths.

---

## Contributors

- Initial development: Development team

---

**Last Updated**: January 19, 2026
