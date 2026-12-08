import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'screens/app_shell.dart';
import 'state/exercise_controller.dart';
import 'state/home_controller.dart';
import 'state/profile_controller.dart';
import 'state/rest_timer_controller.dart';
import 'state/session_controller.dart';
import 'state/theme_controller.dart';

class ConsisApp extends StatelessWidget {
  const ConsisApp({
    super.key,
    this.exerciseController,
    this.homeController,
    this.themeController,
  });

  /// Injection seams for widget tests; production builds the real controllers.
  final ExerciseController? exerciseController;
  final HomeController? homeController;
  final ThemeController? themeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ExerciseController>(
          create: (_) => exerciseController ?? ExerciseController(),
        ),
        ChangeNotifierProvider<HomeController>(
          create: (_) => homeController ?? HomeController(),
        ),
        ChangeNotifierProvider<SessionController>(
          create: (_) => SessionController(),
        ),
        ChangeNotifierProvider<RestTimerController>(
          create: (_) => RestTimerController(),
        ),
        ChangeNotifierProvider<ProfileController>(
          create: (_) => ProfileController(),
        ),
        if (themeController != null)
          ChangeNotifierProvider<ThemeController>.value(value: themeController!)
        else
          ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(),
          ),
      ],
      child: Builder(
        builder: (BuildContext context) {
          final ThemeMode mode = context.watch<ThemeController>().mode;
          return MaterialApp(
            title: 'Consis',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            locale: const Locale('id', 'ID'),
            supportedLocales: const <Locale>[
              Locale('id', 'ID'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
