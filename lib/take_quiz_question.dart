import 'package:flutter/material.dart';
import 'package:quiz_app/data/question.dart';
import 'dart:math';

import 'package:quiz_app/data/question_attempt.dart';

class TakeQuizQuestion extends StatefulWidget {
  final Question question;
  final void Function(QuestionAttempt result) onAnswered;
  final Random? random;

  const TakeQuizQuestion({
    required this.question,
    required this.onAnswered,
    this.random,
    super.key,
  });

  @override
  State<TakeQuizQuestion> createState() => _TakeQuizQuestionState();
}

class _TakeQuizQuestionState extends State<TakeQuizQuestion> {
  late final List<String> shuffledAnswers;
  late final int correctIndex;
  int? selectedIndex;

  @override
  void initState() {
    super.initState();
    final rng = widget.random ?? Random();
    shuffledAnswers = List.of(widget.question.wrongAnswers);
    shuffledAnswers.shuffle(rng);
    correctIndex = rng.nextInt(shuffledAnswers.length + 1);
    shuffledAnswers.insert(correctIndex, widget.question.rightAnswer);
  }

  void _onTap(int index) {
    if (selectedIndex != null) return; // locked
    setState(() => selectedIndex = index);
    widget.onAnswered(
      QuestionAttempt(
        prompt: widget.question.prompt,
        correct: index == correctIndex,
      ),
    ); // notify parent
  }

  Color _tileColor(int index) {
    if (selectedIndex == null) return Colors.transparent;
    if (index == correctIndex) return Colors.green.shade100;
    if (index == selectedIndex) return Colors.red.shade100;
    return Colors.transparent;
  }

  Icon _trailingIcon(int index) {
    if (selectedIndex == null) return const Icon(Icons.circle_outlined);
    if (index == correctIndex)
      return const Icon(Icons.check_circle, color: Colors.green);
    if (index == selectedIndex)
      return const Icon(Icons.cancel, color: Colors.red);
    return const Icon(Icons.circle_outlined);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 16.0,
              ),
              child: Text(
                widget.question.prompt,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ...List.generate(
              shuffledAnswers.length,
              (index) => ListTile(
                tileColor: _tileColor(index),
                title: Text(shuffledAnswers[index]),
                trailing: _trailingIcon(index),
                onTap: () => _onTap(index),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
