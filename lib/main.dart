import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HackerNewsApp());
}

class HackerNewsApp extends StatelessWidget {
  const HackerNewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hacker News',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6600),
        ),
        useMaterial3: true,
        fontFamily: 'Verdana',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE8E8E8),
          space: 1,
          thickness: 1,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
