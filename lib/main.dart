import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'themes/app_theme.dart';
import 'models/note.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(NoteAdapter());

  await Hive.openBox<Note>('notes');
  await Hive.openBox('settings'); // <- TAMBAHAN UNTUK THEME

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static _MyAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MyAppState>();
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Box settings;
  bool isDarkMode = true;

  @override
  void initState() {
    super.initState();

    settings = Hive.box('settings');

    isDarkMode = settings.get('isDarkMode', defaultValue: true);
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
      settings.put('isDarkMode', isDarkMode); // <- SIMPAN PERMANEN
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes App',
      theme: isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
