import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/audio_service.dart';
import 'services/content_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AudioService.init();
  await ContentService.init();
  runApp(const NeuroCareApp());
}

class NeuroCareApp extends StatelessWidget {
  const NeuroCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Petit Pas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF3F7FB),
        primaryColor: const Color(0xFF2B7BB9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B7BB9),
          primary: const Color(0xFF2B7BB9),   // Bleu Océan du logo ("PETIT")
          secondary: const Color(0xFF2DAA73), // Vert Menthe du logo ("PAS")
          tertiary: const Color(0xFFF08A38),  // Orange Corail du logo (constellation)
          surface: Colors.white,
          onSurface: const Color(0xFF2D3748),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1.5,
          shadowColor: const Color(0xFF1F5F99).withAlpha(22),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF2D3748)),
          bodyMedium: TextStyle(color: Color(0xFF2D3748)),
          titleLarge: TextStyle(color: Color(0xFF1A202C)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1A202C),
          elevation: 0,
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('yo', 'NG'),
        Locale('en', 'US'),
      ],
      home: const HomeScreen(),
    );
  }
}
