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

class ConsisApp extends StatelessWidget {
  const ConsisApp({super.key, this.exerciseController, this.homeController});

  /// Injection seams for widget tests; production builds the real controllers.
  final ExerciseController? exerciseController;
  final HomeController? homeController;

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
      ],
      child: MaterialApp(
        title: 'Consis',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        locale: const Locale('id', 'ID'),
        supportedLocales: const <Locale>[Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AppShell(),
      ),
    );
  }
}
