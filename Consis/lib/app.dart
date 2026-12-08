import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/dimens.dart';
import 'core/app_colors.dart';
import 'state/exercise_controller.dart';
import 'state/home_controller.dart';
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
        home: const _FoundationPreview(),
      ),
    );
  }
}

/// Temporary screen proving the tokens render. Replaced by the app shell
/// in issue #9.
class _FoundationPreview extends StatelessWidget {
  const _FoundationPreview();

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Spacer(),
              Text('Consis', style: context.type.display),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Latih. Catat. Konsisten.',
                style: context.type.body.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.card),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: c.heroGradient,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(
                    color: c.border,
                    width: AppSize.border,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('FONDASI SIAP', style: context.type.overline),
                          const SizedBox(height: AppSpacing.xs),
                          Text('Tema & token', style: context.type.h2),
                        ],
                      ),
                    ),
                    Icon(Icons.fitness_center, color: c.accent),
                  ],
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
