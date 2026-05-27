import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/question_list_item.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/widgets/quiz_scaffold.dart';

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
    try {
      final List<QuizAttempt> attempts;
      if (widget.quiz.isCloud) {
        attempts = await context.read<DataConnectQuizRepository>().getAttemptsForQuiz(widget.quiz.id!);
      } else {
        attempts = await context.read<QuizRepository>().getAttemptsForQuiz(widget.quiz.id!);
      }
      if (mounted) setState(() => _attempts = attempts);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load attempts: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuizScaffold(
      title: Text(widget.quiz.title),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'Edit Quiz - Not yet implemented',
          onPressed: () {},
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.quiz.id == null
            ? null
            : () async {
                await context.push('/take-quiz', extra: widget.quiz);
                if (mounted) _loadAttempts();
              },
        icon: const Icon(Icons.play_arrow),
        label: Text(
          widget.quiz.id == null ? 'Save quiz to take it' : 'Take Quiz',
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: widget.quiz.createdBy == null
                    ? Chip(
                        avatar: const Icon(Icons.lock, size: 14),
                        label: const Text('Private'),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Colors.grey.shade200,
                      )
                    : Chip(
                        avatar: const Icon(Icons.person, size: 14),
                        label: Text(widget.quiz.createdBy!),
                        visualDensity: VisualDensity.compact,
                        backgroundColor:
                            Theme.of(context).colorScheme.secondaryContainer,
                      ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                      final correct =
                          attempt.answers.where((a) => a.correct).length;
                      final total = attempt.answers.length;
                      return ListTile(
                        title: Text(
                          'Completed: ${attempt.completed.toLocal().toString().substring(0, 16)}',
                        ),
                        subtitle: Text(
                          'Time to Complete: ${attempt.timeToComplete} seconds. $correct/$total correct',
                        ),
                        onTap: () =>
                            context.push('/quiz-attempt', extra: attempt),
                      );
                    }, childCount: _attempts.length),
                  ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}
