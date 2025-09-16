import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_todo_app/screens/todo_list_screen.dart';
import 'package:my_todo_app/services/todo_service.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TodoService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My ToDo App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF0F4F8), // Lighter, soothing background
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF424874), // Darker, elegant AppBar
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFD6A2E5), // Soft purple for FAB
          foregroundColor: Colors.white,
        ),
      ),
      home: const TodoListScreen(),
    );
  }
}