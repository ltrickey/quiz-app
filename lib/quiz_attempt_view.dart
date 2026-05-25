// shows historical quiz attempt details - fetching with attempt ids

import 'package:flutter/material.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/question_attempt_list_item.dart';
import 'package:quiz_app/widgets/quiz_scaffold.dart';

class QuizAttemptView extends StatelessWidget {
  final QuizAttempt attempt;
  const QuizAttemptView(this.attempt, {super.key});

  @override
  Widget build(BuildContext context) {
    final dt = attempt.completed.toLocal();
    final formattedDt =
        '${dt.month}/${dt.day}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';

    return QuizScaffold(
      title: Text(formattedDt),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Questions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    QuestionAttemptListItem(attempt.answers[index]),
                childCount: attempt.answers.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
