import 'package:go_router/go_router.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:quiz_app/take_quiz_view.dart';

// GoRouter configuration
final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => MyQuizzes(),
    ),
    GoRoute(
      path: '/take-quiz',
      builder: (context, state) => TakeQuizView(quiz: state.extra as Quiz),
    ),

  ],
);


GoRouter get router => _router;
