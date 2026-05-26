//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/quiz_list_item.dart';
import 'package:quiz_app/widgets/quiz_scaffold.dart';
import 'data/quiz_repository.dart';

class MyQuizzes extends StatefulWidget {
  const MyQuizzes({super.key});

  @override
  State<MyQuizzes> createState() => _MyQuizzesState();
}

class _MyQuizzesState extends State<MyQuizzes> {
  List<Quiz> _quizzes = [];
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (_router == null) {
      _router = router;
      router.routerDelegate.addListener(_onNavigated);
      _loadQuizzes();
    }
  }

  void _onNavigated() {
    if (mounted) _loadQuizzes();
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onNavigated);
    super.dispose();
  }

  Future<void> _loadQuizzes() async {
    final localRepo = context.read<QuizRepository>();
    final auth = context.read<AuthNotifier>();
    final localQuizzes = await localRepo.getAll();

    if (!auth.isSignedIn || !mounted) {
      if (mounted) setState(() => _quizzes = localQuizzes);
      return;
    }

    try {
      final remoteRepo = context.read<DataConnectQuizRepository>();
      final remoteQuizzes = await remoteRepo.getAll();
      if (mounted) setState(() => _quizzes = [...remoteQuizzes, ...localQuizzes]);
    } catch (_) {
      if (mounted) setState(() => _quizzes = localQuizzes);
    }
  }

  void _openQuizBuilder() async {
    final localRepo = context.read<QuizRepository>();
    final remoteRepo = context.read<DataConnectQuizRepository>();

    final result = await context.push<(Quiz, bool)>('/quiz-builder');
    if (result == null || !mounted) return;
    final (quiz, saveToCloud) = result;

    try {
      if (saveToCloud) {
        await remoteRepo.save(quiz);
      } else {
        await localRepo.save(quiz);
      }
      if (mounted) _loadQuizzes();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save quiz: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuizScaffold(
      showBackButton: false,
      title: const Text('My Quizzes'),
      floatingActionButton: FloatingActionButton(
        onPressed: _openQuizBuilder,
        tooltip: 'Create a new Quiz',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: _quizzes.isEmpty
            ? const Center(child: Text('No quizzes yet! Make one!'))
            : ListView.builder(
                itemCount: _quizzes.length,
                itemBuilder: (context, index) => QuizListItem(_quizzes[index]),
              ),
      ),
    );
  }
}
