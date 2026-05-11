import 'package:flutter/material.dart';
import 'package:quiz_app/data/question_attempt.dart';

class QuestionAttemptListItem extends StatelessWidget {
  /// Stateless Widget to display the prompt of the question 
  /// and whether or not the user got it wrong or right
  final QuestionAttempt qAttempt;

  const QuestionAttemptListItem(this.qAttempt, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 16.0,
              ),
              child: Text(
                qAttempt.prompt,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
                qAttempt.correct ? "Correct" : "Incorrect",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}
