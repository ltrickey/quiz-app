import 'package:go_router/go_router.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:quiz_app/profile_screen.dart';
import 'package:quiz_app/quiz_attempt_view.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_view.dart';
import 'package:quiz_app/take_quiz_view.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MyQuizzes()),
    GoRoute(
      path: '/take-quiz',
      builder: (context, state) => TakeQuizView(quiz: state.extra as Quiz),
    ),
    GoRoute(
      path: '/quiz',
      builder: (context, state) => QuizView(state.extra as Quiz),
    ),
    GoRoute(
      path: '/quiz-builder',
      builder: (context, state) => const QuizBuilder(),
    ),
    GoRoute(
      path: '/quiz-attempt',
      builder: (context, state) => QuizAttemptView(state.extra as QuizAttempt),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);

GoRouter get router => _router;
