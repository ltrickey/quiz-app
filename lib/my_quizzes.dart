//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_list_item.dart';
import 'data/quiz_repository.dart';

class MyQuizzes extends StatefulWidget {
  const MyQuizzes({super.key});

  @override
  State<MyQuizzes> createState() => _MyQuizzesState();
}

class _MyQuizzesState extends State<MyQuizzes> {
  List<Quiz> _quizzes = [];

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    final repo = context.read<QuizRepository>();
    final quizzes = await repo.getAll();
    setState(() => _quizzes = quizzes);
  }

  void _openQuizBuilder() async {
    final repo = context.read<QuizRepository>();
    final quiz = await Navigator.push<Quiz>(
      context,
      MaterialPageRoute(builder: (_) => const QuizBuilder()),
    );
    if (quiz != null && mounted) {
      await repo.save(quiz);
      await _loadQuizzes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Quizzes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create a new Quiz',
            onPressed: _openQuizBuilder,
          ),
        ],
        actionsPadding: const EdgeInsets.all(2),
      ),
      body: SafeArea(
        child: _quizzes.isEmpty ? Text("No quizzes yet! Make one!") : 
        ListView.builder(
          itemCount: _quizzes.length,
          itemBuilder: (context, index) => QuizListItem(_quizzes[index]),
        ),
      ),
    );
  }
}
