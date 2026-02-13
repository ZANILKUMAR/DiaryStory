import 'package:flutter/material.dart';

/// Theme definitions for DiaryStory
class AppTheme {
  final ThemeData lightTheme;
  final ThemeData darkTheme;

  const AppTheme({
    required this.lightTheme,
    required this.darkTheme,
  });

  /// Classic Blue Theme - Professional and Modern
  factory AppTheme.classic() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066CC),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.white,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066CC),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
    );
  }

  /// Pastel Theme - Soft and Warm
  factory AppTheme.pastel() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF69B4),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFFFF5F7),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF69B4),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF2A1A1F),
      ),
    );
  }

  /// Nature Theme - Green and Earthy
  factory AppTheme.nature() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        fontFamily: 'Merriweather',
        scaffoldBackgroundColor: const Color(0xFFF1F8F5),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF66BB6A),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Merriweather',
        scaffoldBackgroundColor: const Color(0xFF1B2B24),
      ),
    );
  }

  /// Ocean Theme - Cool and Refreshing
  factory AppTheme.ocean() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00838F),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF0F7F8),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DD0E1),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF0D2D35),
      ),
    );
  }

  /// Sunset Theme - Warm and Energetic
  factory AppTheme.sunset() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6F00),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFFFF3E0),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB74D),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF2B1A0F),
      ),
    );
  }

  /// Midnight Theme - Deep and Mysterious
  factory AppTheme.midnight() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5E35B1),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF3E5F5),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFCE93D8),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF1A0A2E),
      ),
    );
  }

  /// Forest Theme - Dark and Sophisticated
  factory AppTheme.forest() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.light,
        ),
        fontFamily: 'Merriweather',
        scaffoldBackgroundColor: const Color(0xFFF0F5F0),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Merriweather',
        scaffoldBackgroundColor: const Color(0xFF0D2416),
      ),
    );
  }

  /// Tropical Theme - Vibrant and Playful
  factory AppTheme.tropical() {
    return AppTheme(
      lightTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD81B60),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFFCE4EC),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF4081),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFF25000E),
      ),
    );
  }
}

/// Available theme types
enum ThemeType {
  classic,
  pastel,
  nature,
  ocean,
  sunset,
  midnight,
  forest,
  tropical;

  String get displayName {
    return switch (this) {
      ThemeType.classic => 'Classic',
      ThemeType.pastel => 'Pastel',
      ThemeType.nature => 'Nature',
      ThemeType.ocean => 'Ocean',
      ThemeType.sunset => 'Sunset',
      ThemeType.midnight => 'Midnight',
      ThemeType.forest => 'Forest',
      ThemeType.tropical => 'Tropical',
    };
  }

  AppTheme get theme {
    return switch (this) {
      ThemeType.classic => AppTheme.classic(),
      ThemeType.pastel => AppTheme.pastel(),
      ThemeType.nature => AppTheme.nature(),
      ThemeType.ocean => AppTheme.ocean(),
      ThemeType.sunset => AppTheme.sunset(),
      ThemeType.midnight => AppTheme.midnight(),
      ThemeType.forest => AppTheme.forest(),
      ThemeType.tropical => AppTheme.tropical(),
    };
  }
}
