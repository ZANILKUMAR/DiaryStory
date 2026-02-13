import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:diary_story/config/theme.dart';
import 'package:diary_story/core/providers/app_providers.dart';

/// Theme type provider
final themeTypeProvider = StateProvider<ThemeType>((ref) {
  return ThemeType.classic;
});

/// App theme provider
final appThemeProvider = Provider<AppTheme>((ref) {
  final themeType = ref.watch(themeTypeProvider);
  return themeType.theme;
});

/// Theme mode provider
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

/// Font family provider
final fontFamilyProvider = StateProvider<String>((ref) {
  return 'Poppins';
});

/// Font size multiplier provider
final fontSizeMultiplierProvider = StateProvider<double>((ref) {
  return 1.0;
});

/// Save theme preference
Future<void> saveThemePreference(
  dynamic ref,
  ThemeType themeType,
) async {
  ref.read(themeTypeProvider.notifier).state = themeType;
  
  try {
    // Persist to database
    final database = ref.read(appDatabaseProvider);
    await database.saveSetting('theme_type', themeType.name).timeout(
      const Duration(seconds: 2),
    );
  } catch (e) {
    // Silently fail on web or if database is not available
  }
}

/// Load theme preference
Future<void> loadThemePreference(dynamic ref) async {
  try {
    final database = ref.read(appDatabaseProvider);
    final savedTheme = await database.getSetting('theme_type').timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
    
    if (savedTheme != null) {
      try {
        final themeType = ThemeType.values.byName(savedTheme);
        ref.read(themeTypeProvider.notifier).state = themeType;
      } catch (e) {
        // If saved theme is invalid, use default
        ref.read(themeTypeProvider.notifier).state = ThemeType.classic;
      }
    }
  } catch (e) {
    // On error, use default theme
    ref.read(themeTypeProvider.notifier).state = ThemeType.classic;
  }
}

/// Save font preference
Future<void> saveFontPreference(
  dynamic ref,
  String fontFamily,
) async {
  ref.read(fontFamilyProvider.notifier).state = fontFamily;
  
  try {
    final database = ref.read(appDatabaseProvider);
    await database.saveSetting('font_family', fontFamily).timeout(
      const Duration(seconds: 2),
    );
  } catch (e) {
    // Silently fail on web or if database is not available
  }
}
