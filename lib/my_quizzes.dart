//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
  List<Quiz> _localQuizzes = [];
  List<Quiz> _cloudQuizzes = [];
  bool _cloudLoading = false;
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
    final localQuizzes = await localRepo.getAll();
    if (mounted) setState(() => _localQuizzes = localQuizzes);

    if (!mounted) return;
    setState(() => _cloudLoading = true);
    try {
      final remoteRepo = context.read<DataConnectQuizRepository>();
      final cloudQuizzes = await remoteRepo.getAll();
      if (mounted) {
        setState(() {
          _cloudQuizzes = cloudQuizzes;
          _cloudLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cloudLoading = false);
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
      title: const Text('Quizzes'),
      floatingActionButton: FloatingActionButton(
        onPressed: _openQuizBuilder,
        tooltip: 'Create a new Quiz',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _sectionHeader('My Quizzes'),
            if (_localQuizzes.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('No local quizzes yet. Make one!'),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => QuizListItem(_localQuizzes[index]),
                  childCount: _localQuizzes.length,
                ),
              ),
            _sectionHeader('Community Quizzes'),
            if (_cloudLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (_cloudQuizzes.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('No community quizzes yet.'),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => QuizListItem(_cloudQuizzes[index]),
                  childCount: _cloudQuizzes.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _sectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
