import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/take_quiz_question.dart';
import 'package:quiz_app/widgets/quiz_scaffold.dart';
import 'package:quiz_app/widgets/star_rating.dart';
import 'package:provider/provider.dart';

const int maxInteger = 0x7FFFFFFFFFFFFFFF;

class TakeQuizView extends StatefulWidget {
  final Quiz quiz;
  const TakeQuizView({required this.quiz, super.key});

  @override
  State<TakeQuizView> createState() => _TakeQuizViewState();
}

class _TakeQuizViewState extends State<TakeQuizView> {
  int numAnswered = 0;
  int numCorrect = 0;
  late Timer _timer;
  int? remainingSeconds;
  final List<QuestionAttempt> _results = [];

  @override
  void initState() {
    super.initState();
    if (widget.quiz.quizTime != null) {
      remainingSeconds = widget.quiz.quizTime;
    } else {
      // if there is no default time set it for high default
      remainingSeconds = maxInteger;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        remainingSeconds = remainingSeconds! - 1;
        if (remainingSeconds! <= 0) {
          _timer.cancel();
          _showResults();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _onAnswered(QuestionAttempt result) {
    ///callback function to set sate here tracking answered and correct questions
    ///passed through to child Widgets so they can update shared state,
    setState(() {
      numAnswered++;
      if (result.correct) numCorrect++;
      // need to also for each question, pull out the prompt and whether it was correct or not.
      _results.add(result);
    });
  }

  Future<void> _showResults() async {
    _timer.cancel();
    final timeToComplete =
        (widget.quiz.quizTime ?? maxInteger) - remainingSeconds!;
    final attempt = QuizAttempt(
      quizId: widget.quiz.id ?? '',
      completed: DateTime.now(),
      timeToComplete: timeToComplete,
      answers: _results,
    );
    try {
      if (widget.quiz.isCloud) {
        await context.read<DataConnectQuizRepository>().saveAttempt(attempt);
      } else {
        await context.read<QuizRepository>().saveAttempt(attempt);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save attempt: $e')),
        );
      }
    }
    if (!mounted) return;
    final isCloud = widget.quiz.isCloud;
    int selectedRating = 0;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Results'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Answered: $numAnswered/${widget.quiz.questions.length}\n'
                'Correct: $numCorrect${numAnswered > 0 ? ' (${(numCorrect / numAnswered * 100).round()}% of answered)' : ''}',
              ),
              if (isCloud) ...[
                const SizedBox(height: 16),
                const Text('Rate this quiz:'),
                const SizedBox(height: 8),
                StarRating(
                  value: selectedRating,
                  onRated: (rating) async {
                    setDialogState(() => selectedRating = rating);
                    try {
                      await context
                          .read<DataConnectQuizRepository>()
                          .rateQuiz(widget.quiz.id!, rating);
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to save rating: $e')),
                        );
                      }
                    }
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Back To Quiz List'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = numAnswered > 0;
    final timerLow = remainingSeconds != null && remainingSeconds! <= 30;

    return QuizScaffold(
      title: Text(
        '${widget.quiz.title} — $numAnswered/${widget.quiz.questions.length} answered',
      ),
      body: SafeArea(
        child: Column(
          children: [
            // only show remaining seconds if there is a user provided timer
            // otherwise we still run the timer but don't show remaining seconds.
            if (widget.quiz.quizTime != null)
              Container(
                width: double.infinity,
                color: timerLow ? Colors.red.shade100 : Colors.blue.shade50,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Time remaining: ${remainingSeconds}s',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: timerLow
                        ? Colors.red.shade800
                        : Colors.blue.shade800,
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 80.0),
                itemCount: widget.quiz.questions.length,
                itemBuilder: (context, index) => TakeQuizQuestion(
                  question: widget.quiz.questions[index],
                  onAnswered: _onAnswered,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: canSubmit ? _showResults : null,
        icon: const Icon(Icons.check),
        label: Text(canSubmit ? 'Submit' : 'Answer a question to submit'),
        backgroundColor: canSubmit ? null : Colors.grey,
      ),
    );
  }
}
