import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/config/router.dart';
import 'package:diary_story/features/auth/presentation/screens/splash_screen.dart';
import 'package:diary_story/features/theme/presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Handle platform exceptions gracefully (e.g., clipboard access issues on web)
  FlutterError.onError = (FlutterErrorDetails details) {
    final errorString = details.exception.toString();
    // Ignore clipboard-related errors on web
    if (errorString.contains('Clipboard') || errorString.contains('has_strings')) {
      return;
    }
    FlutterError.presentError(details);
  };

  runApp(
    const ProviderScope(
      child: DiaryStoryApp(),
    ),
  );
}

class DiaryStoryApp extends ConsumerWidget {
  const DiaryStoryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final theme = ref.watch(appThemeProvider);

    return MaterialApp(
      title: 'DiaryStory',
      theme: theme.lightTheme,
      darkTheme: theme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
      onGenerateRoute: AppRouter.generateRoute,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return child ?? const SplashScreen();
      },
    );
  }}