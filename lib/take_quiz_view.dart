import 'package:flutter/material.dart';
import 'package:quiz_app/quiz.dart';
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

  void _onAnswered(bool correct) {
    ///callback function to set sate here tracking answered and correct questions
    ///passed through to child Widgets so they can update shared state,
    setState(() {
      numAnswered++;
      if (correct) numCorrect++;
    });
  }

  void _showResults() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Results'),
        content: Text('You got ${numCorrect / widget.quiz.questions.length * 100} percent of questions correct!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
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
    final allAnswered = numAnswered == widget.quiz.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.quiz.title} — $numAnswered/${widget.quiz.questions.length} answered'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: widget.quiz.questions.length,
          itemBuilder: (context, index) => TakeQuizQuestion(
            question: widget.quiz.questions[index],
            onAnswered: _onAnswered,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: allAnswered ? _showResults : null,
        icon: const Icon(Icons.check),
        label: Text(allAnswered ? 'Submit' : '$numAnswered/${widget.quiz.questions.length} answered'),
        backgroundColor: allAnswered ? null : Colors.grey,
      ),
    );
  }
}