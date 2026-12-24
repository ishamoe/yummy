import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_state.dart';
import 'screens/main_shell.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/preferences_service.dart';
import 'services/recipe_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();

  final appState = AppState(
    prefs: PreferencesService(),
    recipeService: RecipeService(),
    authService: AuthService(),
  );
  await appState.init();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const YummyApp(),
    ),
  );
}

class YummyApp extends StatelessWidget {
  const YummyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return MaterialApp(
      title: 'Yummy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: state.locale,
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShell(),
    );
  }
}
