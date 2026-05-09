//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';
import 'package:quiz_app/quiz.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_list_item.dart';
import 'sample_quizzes.dart';


class MyQuizzes extends StatefulWidget {
  const MyQuizzes({super.key});

  @override
  State<MyQuizzes> createState() => _MyQuizzesState();
}

class _MyQuizzesState extends State<MyQuizzes> {

  void _openQuizBuilder() async {
    final quiz = await Navigator.push<Quiz>(
      context,
      MaterialPageRoute(builder: (_) => const QuizBuilder()),
    );
    //if when we pop out of builder, there is a quiz saved,
    //Add it to samplequizes - todo: hook up Floor
    if (quiz != null) {
      setState(() {
        sampleQuizzes.add(quiz);
      });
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
        child: ListView.builder(
          itemCount: sampleQuizzes.length,
          itemBuilder: (context, index) => QuizListItem(sampleQuizzes[index]),
        ),
      ),
    );
  }
}

