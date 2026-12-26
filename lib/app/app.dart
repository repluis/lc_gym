import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../presentation/auth/screens/auth_gate.dart';
import '../presentation/theme/app_theme.dart';
import 'di.dart';

class GymApp extends StatelessWidget {
  final AppDependencies deps;

  const GymApp({super.key, required this.deps});

  @override
  Widget build(BuildContext context) {
    final themeController = deps.themeController;
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) => MaterialApp(
        title: 'LC Gym',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeController.materialMode,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AuthGate(deps: deps),
      ),
    );
  }
}
