import 'package:flutter/material.dart';
import 'package:quiz_app/quiz.dart';

class QuizListItem extends StatelessWidget {
  /// Stateless Widget to display the name, description and num questions of
  /// a quiz in a list view
  final Quiz quiz;
  const QuizListItem(this.quiz, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: ListTile(
          title: Text(quiz.title),
          subtitle: Text(quiz.description),
          trailing: Text('${quiz.numQuestions} questions'),
        ),
      ),
    );
  }
}
