import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'splash_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quiz Launcher',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.lightBlue.shade50,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade900,
            foregroundColor: Colors.white,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF0D47A1)),
          bodyMedium: TextStyle(color: Color(0xFF0D47A1)),
          bodySmall: TextStyle(color: Color(0xFF0D47A1)),
          headlineLarge: TextStyle(color: Color(0xFF0D47A1)),
          headlineMedium: TextStyle(color: Color(0xFF0D47A1)),
          headlineSmall: TextStyle(color: Color(0xFF0D47A1)),
          titleLarge: TextStyle(color: Color(0xFF0D47A1)),
          titleMedium: TextStyle(color: Color(0xFF0D47A1)),
          titleSmall: TextStyle(color: Color(0xFF0D47A1)),
          labelLarge: TextStyle(color: Color(0xFF0D47A1)),
          labelMedium: TextStyle(color: Color(0xFF0D47A1)),
          labelSmall: TextStyle(color: Color(0xFF0D47A1)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}
