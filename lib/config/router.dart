import 'package:flutter/material.dart';
import 'package:diary_story/config/database.dart';
import 'package:diary_story/features/auth/presentation/screens/splash_screen.dart';
import 'package:diary_story/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:diary_story/features/auth/presentation/screens/lock_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/home_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/new_entry_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/calendar_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/mood_analytics_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/gratitude_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/memory_capsule_screen.dart';
import 'package:diary_story/features/settings/presentation/screens/settings_screen.dart';
import 'package:diary_story/features/settings/presentation/screens/backup_restore_screen.dart';
import 'package:diary_story/features/diary/presentation/screens/search_screen.dart';

/// App router for navigation
class AppRouter {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String lock = '/lock';
  static const String home = '/home';
  static const String newEntry = '/new-entry';
  static const String calendar = '/calendar';
  static const String moodAnalytics = '/mood-analytics';
  static const String gratitude = '/gratitude';
  static const String memoryCapsule = '/memory-capsule';
  static const String settingsRoute = '/settings';
  static const String backupRestore = '/backup-restore';
  static const String search = '/search';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    Widget screen = const SplashScreen();

    switch (routeSettings.name) {
      case splash:
        screen = const SplashScreen();
        break;
      case onboarding:
        screen = const OnboardingScreen();
        break;
      case lock:
        screen = const LockScreen();
        break;
      case home:
        screen = const HomeScreen();
        break;
      case newEntry:
        final entry = routeSettings.arguments as DiaryEntry?;
        screen = NewEntryScreen(existingEntry: entry);
        break;
      case calendar:
        screen = const CalendarScreen();
        break;
      case moodAnalytics:
        screen = const MoodAnalyticsScreen();
        break;
      case gratitude:
        screen = const GratitudeScreen();
        break;
      case memoryCapsule:
        screen = const MemoryCapsuleScreen();
        break;
      case settingsRoute:
        screen = const SettingsScreen();
        break;
      case backupRestore:
        screen = const BackupRestoreScreen();
        break;
      case search:
        screen = const SearchScreen();
        break;
      default:
        screen = const SplashScreen();
    }

    return MaterialPageRoute(builder: (_) => screen);
  }
}
