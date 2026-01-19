import 'package:flutter/material.dart';

/// Theme definitions for DiaryStory
class AppTheme {
  final ThemeData lightTheme;
  final ThemeData darkTheme;

  const AppTheme({
    required this.lightTheme,
    required this.darkTheme,
  });

  factory AppTheme.light() {
    return AppTheme(
      lightTheme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
    );
  }

  factory AppTheme.dark() {
    return AppTheme(
      lightTheme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
    );
  }

  factory AppTheme.pastel() {
    return AppTheme(
      lightTheme: _buildPastelLightTheme(),
      darkTheme: _buildPastelDarkTheme(),
    );
  }

  factory AppTheme.nature() {
    return AppTheme(
      lightTheme: _buildNatureLightTheme(),
      darkTheme: _buildNatureDarkTheme(),
    );
  }

  factory AppTheme.neon() {
    return AppTheme(
      lightTheme: _buildNeonLightTheme(),
      darkTheme: _buildNeonDarkTheme(),
    );
  }
}

// Light Theme
ThemeData _buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.light,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: Colors.white,
  );
}

// Dark Theme
ThemeData _buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: const Color(0xFF121212),
  );
}

// Pastel Light Theme
ThemeData _buildPastelLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFFB3BA),
      brightness: Brightness.light,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: const Color(0xFFFFF8F8),
  );
}

// Pastel Dark Theme
ThemeData _buildPastelDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFFFB3BA),
      brightness: Brightness.dark,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: const Color(0xFF2A2A2A),
  );
}

// Nature Light Theme
ThemeData _buildNatureLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      brightness: Brightness.light,
    ),
    fontFamily: 'Merriweather',
    scaffoldBackgroundColor: const Color(0xFFF5F7F1),
  );
}

// Nature Dark Theme
ThemeData _buildNatureDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      brightness: Brightness.dark,
    ),
    fontFamily: 'Merriweather',
    scaffoldBackgroundColor: const Color(0xFF1B1B1B),
  );
}

// Neon Light Theme
ThemeData _buildNeonLightTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00FF41),
      brightness: Brightness.light,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: const Color(0xFF0A0A0A),
  );
}

// Neon Dark Theme
ThemeData _buildNeonDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF00FF41),
      brightness: Brightness.dark,
    ),
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: const Color(0xFF0A0A0A),
  );
}

/// Available theme types
enum ThemeType {
  light,
  dark,
  pastel,
  nature,
  neon;

  String get displayName {
    return switch (this) {
      ThemeType.light => 'Light',
      ThemeType.dark => 'Dark',
      ThemeType.pastel => 'Pastel',
      ThemeType.nature => 'Nature',
      ThemeType.neon => 'Neon',
    };
  }

  AppTheme get theme {
    return switch (this) {
      ThemeType.light => AppTheme.light(),
      ThemeType.dark => AppTheme.dark(),
      ThemeType.pastel => AppTheme.pastel(),
      ThemeType.nature => AppTheme.nature(),
      ThemeType.neon => AppTheme.neon(),
    };
  }
}
