import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/config/database.dart';

/// Database provider
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Database provider must be overridden');
});

/// Auth provider
final authStateProvider = StateProvider<AuthState>((ref) {
  return const AuthState.initial();
});

/// Daily affirmations provider
final dailyAffirmationProvider = FutureProvider<String>((ref) async {
  return _getRandomAffirmation();
});

String _getRandomAffirmation() {
  final affirmations = [
    "You are capable of amazing things.",
    "Today is full of possibilities.",
    "Your potential is limitless.",
    "You are worthy of love and respect.",
    "Your dreams matter.",
    "You are stronger than you think.",
    "Every day brings new opportunities.",
    "You deserve to be happy.",
    "Your voice matters.",
    "You are enough.",
  ];

  return affirmations[(DateTime.now().millisecondsSinceEpoch ~/ 1000) % affirmations.length];
}

/// Auth state
class AuthState {
  final bool isAuthenticated;
  final bool isFirstLaunch;
  final DateTime? lastActivityTime;

  const AuthState({
    this.isAuthenticated = false,
    this.isFirstLaunch = true,
    this.lastActivityTime,
  });

  const AuthState.initial()
      : isAuthenticated = false,
        isFirstLaunch = true,
        lastActivityTime = null;

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isFirstLaunch,
    DateTime? lastActivityTime,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      lastActivityTime: lastActivityTime ?? this.lastActivityTime,
    );
  }
}
