import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'navigation/app_routes.dart';
import 'navigation/main_screen.dart';
import 'theme/strikr_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Strikr',
      theme: buildStrikrTheme(),
      darkTheme: buildStrikrTheme(),
      themeMode: ThemeMode.dark,

      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],

      home: const MainScreen(),
      routes: {AppRoutes.main: (context) => const MainScreen()},
    );
  }
}
