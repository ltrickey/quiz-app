import 'package:flutter/material.dart';
import 'package:quiz_app/question.dart';
import 'dart:math';

//TODO: Second class that is statefulQuestionListItem?
class QuestionListItem extends StatelessWidget {
  /// Stateless Widget to display the name, description and num questions of
  /// a quiz in a list view
  final Question question;
  late final List<String> shuffledAnswers;
  late final int correctIndex;

  QuestionListItem(this.question, {super.key}) {
    shuffledAnswers = question.wrongAnswers.values.toList();
    correctIndex = Random().nextInt(4);
    shuffledAnswers.insert(correctIndex, question.rightAnswer);
  }


  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Text(
                question.prompt,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(),
            ...shuffledAnswers.map((answer) => Text(answer))
          ],
        ),
      ),
    );
  }
}
