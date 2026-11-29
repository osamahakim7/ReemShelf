import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'providers/library_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (_) => LibraryProvider()..loadLibrary(),
      child: const ReemShelfApp(),
    ),
  );
}

class ReemShelfApp extends StatefulWidget {
  const ReemShelfApp({super.key});

  @override
  State<ReemShelfApp> createState() => _ReemShelfAppState();
}

class _ReemShelfAppState extends State<ReemShelfApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReemShelf',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      home: HomeScreen(
        onThemeToggle: toggleTheme,
        isDarkMode: isDarkMode,
      ),
    );
  }
}