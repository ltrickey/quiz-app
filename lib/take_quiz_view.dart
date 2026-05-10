import 'dart:async';
import 'package:flutter/material.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/take_quiz_question.dart';

class TakeQuizView extends StatefulWidget {
  final Quiz quiz;
  const TakeQuizView({required this.quiz, super.key});

  @override
  State<TakeQuizView> createState() => _TakeQuizViewState();
}

class _TakeQuizViewState extends State<TakeQuizView> {
  int numAnswered = 0;
  int numCorrect = 0;
  Timer? _timer;
  int? remainingSeconds;

  @override
  void initState() {
    super.initState();
    if (widget.quiz.quizTime != null) {
      remainingSeconds = widget.quiz.quizTime;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          remainingSeconds = remainingSeconds! - 1;
          if (remainingSeconds! <= 0) {
            _timer?.cancel();
            _showResults();
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onAnswered(bool correct) {
    ///callback function to set sate here tracking answered and correct questions
    ///passed through to child Widgets so they can update shared state,
    setState(() {
      numAnswered++;
      if (correct) numCorrect++;
    });
  }

  void _showResults() {
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Results'),
        content: Text(
          'Answered: $numAnswered/${widget.quiz.questions.length}\n'
          'Correct: $numCorrect${numAnswered > 0 ? ' (${(numCorrect / numAnswered * 100).round()}% of answered)' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () { //TODO: NAvigator
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back To Quiz List'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = numAnswered > 0;
    final timerLow = remainingSeconds != null && remainingSeconds! <= 30;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.quiz.title} — $numAnswered/${widget.quiz.questions.length} answered'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (remainingSeconds != null)
              Container(
                width: double.infinity,
                color: timerLow ? Colors.red.shade100 : Colors.blue.shade50,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Time remaining: ${remainingSeconds}s',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: timerLow ? Colors.red.shade800 : Colors.blue.shade800,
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