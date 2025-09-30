import 'package:flutter/material.dart';
import 'package:anothertry/main_screen.dart';
import 'package:anothertry/AddNotePage.dart'; // Import AddNotePage
import 'package:anothertry/services/gemini_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_quill/flutter_quill.dart' show FlutterQuillLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:anothertry/theme.dart';
import 'package:anothertry/Widgtes/ToDoListState.dart'; // Import ToDoListState

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<GeminiService>(
          create: (_) => GeminiService('YOUR_GEMINI_API_KEY'), // Replace with your actual API key
        ),
        ChangeNotifierProvider<ToDoListState>(
          create: (_) => ToDoListState(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Productivity App",
      theme: AppTheme.darkTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
      ],
      initialRoute: '/',
      routes: {
        '/': (context) => const MainScreen(),
        '/addNote': (context) {
  final args = ModalRoute.of(context)!.settings.arguments as Map<String, String?>?;
  return AddNotePage(
    initialTitle: args?['title'],
    initialContent: args?['content'],
  );
},
      },
    );
  }
}
