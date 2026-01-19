import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:diary_story/config/theme.dart';
import 'package:diary_story/core/providers/app_providers.dart';

/// Theme type provider
final themeTypeProvider = StateProvider<ThemeType>((ref) {
  return ThemeType.light;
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
  Ref ref,
  ThemeType themeType,
) async {
  ref.read(themeTypeProvider.notifier).state = themeType;
  
  // Persist to database
  final database = ref.read(appDatabaseProvider);
  await database.saveSetting('theme_type', themeType.name);
}

/// Load theme preference
Future<void> loadThemePreference(Ref ref) async {
  final database = ref.read(appDatabaseProvider);
  final savedTheme = await database.getSetting('theme_type');
  
  if (savedTheme != null) {
    try {
      final themeType = ThemeType.values.byName(savedTheme);
      ref.read(themeTypeProvider.notifier).state = themeType;
    } catch (e) {
      // If saved theme is invalid, use default
      ref.read(themeTypeProvider.notifier).state = ThemeType.light;
    }
  }
}

/// Save font preference
Future<void> saveFontPreference(
  Ref ref,
  String fontFamily,
) async {
  ref.read(fontFamilyProvider.notifier).state = fontFamily;
  
  final database = ref.read(appDatabaseProvider);
  await database.saveSetting('font_family', fontFamily);
}
