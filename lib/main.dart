import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/config/database.dart';
import 'package:diary_story/config/router.dart';
import 'package:diary_story/features/auth/presentation/screens/splash_screen.dart';
import 'package:diary_story/features/theme/presentation/providers/theme_provider.dart';
import 'package:diary_story/core/providers/app_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final database = AppDatabase();
  
  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const DiaryStoryApp(),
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
    );
  }
}
