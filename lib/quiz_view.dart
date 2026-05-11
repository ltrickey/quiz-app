import 'package:flutter/material.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/question_list_item.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/take_quiz_view.dart';
import 'package:quiz_app/quiz_attempt_view.dart';

import 'package:provider/provider.dart';

class QuizView extends StatefulWidget {
  final Quiz quiz;

  const QuizView(this.quiz, {super.key});

  @override
  State<StatefulWidget> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  List<QuizAttempt> _attempts = [];

  @override
  void initState() {
    super.initState();
    _loadAttempts();
  }

  Future<void> _loadAttempts() async {
    if (widget.quiz.id == null) return;
    final repo = context.read<QuizRepository>();
    final attempts = await repo.getAttemptsForQuiz(widget.quiz.id!);
    setState(() => _attempts = attempts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            tooltip: 'Edit Quiz - Not yet implemented',
            onPressed: () {
              //TODO: implement Navigator.push to EDIT this quiz using quiz builder
            },
          ),
        ],
        actionsPadding: EdgeInsets.all(2),
      ),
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
                    QuestionListItem(widget.quiz.questions[index]),
                childCount: widget.quiz.questions.length,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Past Attempts',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            _attempts.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('No attempts yet.'),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final attempt = _attempts[index];
                      final correct = attempt.answers
                          .where((a) => a.correct)
                          .length;
                      final total = attempt.answers.length;
                      return ListTile(
                        title: Text(
                          'Completed: ${attempt.completed.toLocal().toString().substring(0, 16)}',
                        ),
                        subtitle: Text(
                          'Time to Complete: ${attempt.timeToComplete} seconds. $correct/$total correct',
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) {
                                return QuizAttemptView(attempt);
                              },
                            ),
                          );
                        }, //TODO: Add navigation here to attempt details!,
                      );
                    }, childCount: _attempts.length),
                  ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
      //TODO: Need to update to use router and integrate with FLOOR here.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.quiz.id == null
            ? null
            : () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TakeQuizView(quiz: widget.quiz),
                  ),
                );
                if (mounted) _loadAttempts();
              },
        icon: const Icon(Icons.play_arrow),
        label: Text(
          widget.quiz.id == null ? 'Save quiz to take it' : 'Take Quiz',
        ),
      ),
    );
  }
}
