import 'package:flutter/material.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:go_router/go_router.dart';

class QuizListItem extends StatelessWidget {
  /// Stateless Widget to display the name, description and num questions of
  /// a quiz in a list view
  final Quiz quiz;
  const QuizListItem(this.quiz, {super.key});

  @override
  Widget build(BuildContext context) {
    final badge = quiz.createdBy == null
        ? Chip(
            avatar: const Icon(Icons.lock, size: 14),
            label: const Text('Private'),
            visualDensity: VisualDensity.compact,
            backgroundColor: Colors.grey.shade200,
          )
        : Chip(
            avatar: const Icon(Icons.person, size: 14),
            label: Text(quiz.createdBy!),
            visualDensity: VisualDensity.compact,
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          );

    return Card(
      child: InkWell(
        onTap: () => context.push('/quiz', extra: quiz),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: ListTile(
            title: Text(quiz.title),
            subtitle: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quiz.description),
                const SizedBox(height: 4),
                badge,
              ],
            ),
            trailing: Text('${quiz.numQuestions} question(s)'),
            isThreeLine: true,
          ),
        ),
      ),
    );
  }
}
