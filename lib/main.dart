import 'package:flutter/material.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.getInstance();
  final repository = FloorQuizRepository(database);
  runApp(
    Provider<QuizRepository>(
      create: (_) => repository,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyQuizzes(),
    );
  }
}

