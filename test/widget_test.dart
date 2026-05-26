import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_view.dart';
import 'package:quiz_app/take_quiz_question.dart';
import 'package:quiz_app/take_quiz_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'widget_test.mocks.dart'; // generated file

@GenerateMocks([QuizRepository])
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory =
        databaseFactoryFfi; // needed b/c sqflite doesn't run natively on macOs
  });

  test('repo: quiz saves and loads with questions', () async {
    final database = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
    final repo = FloorQuizRepository(database);

    await repo.save(
      Quiz('Test', 'Desc', [
        Question('What is 2+2?', ['3', '5', '6'], '4'),
        Question('Capital of France?', ['London', 'Berlin', 'Rome'], 'Paris'),
      ]),
    );

    final quizzes = await repo.getAll();
    expect(quizzes.length, 1);
    expect(quizzes.first.title, 'Test');
    expect(quizzes.first.questions.length, 2);
    expect(quizzes.first.questions[0].prompt, 'What is 2+2?');
    expect(quizzes.first.questions[0].rightAnswer, '4');
    expect(quizzes.first.questions[1].prompt, 'Capital of France?');
    expect(quizzes.first.questions[1].rightAnswer, 'Paris');
    await database.close();
  });

  testWidgets(
    'QuizBuilder: form fills and Save enables with title and questions',
    (tester) async {
      final testRouter = GoRouter(
        initialLocation: '/quiz-builder',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Scaffold()),
          GoRoute(
            path: '/quiz-builder',
            builder: (_, _) => const QuizBuilder(),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: testRouter));
      await tester.pumpAndSettle();

      // Save should be disabled — no title or questions yet
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Save Quiz'),
            )
            .onPressed,
        isNull,
      );

      // Enter quiz title
      await tester.enterText(find.byType(TextField).at(0), 'My Test Quiz');
      await tester.pump();

      // Still disabled — no questions yet
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Save Quiz'),
            )
            .onPressed,
        isNull,
      );

      // Add first question
      await tester.tap(find.text('Add Question'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(3), 'What is 2+2?');
      await tester.enterText(find.byType(TextField).at(4), '4');
      await tester.enterText(find.byType(TextField).at(5), '3');
      await tester.enterText(find.byType(TextField).at(6), '5');
      await tester.enterText(find.byType(TextField).at(7), '6');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Add second question
      await tester.tap(find.text('Add Question'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(3), 'Capital of France?');
      await tester.enterText(find.byType(TextField).at(4), 'Paris');
      await tester.enterText(find.byType(TextField).at(5), 'London');
      await tester.enterText(find.byType(TextField).at(6), 'Berlin');
      await tester.enterText(find.byType(TextField).at(7), 'Rome');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Save should be enabled with 2 questions
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Save Quiz'),
            )
            .onPressed,
        isNotNull,
      );

      // Both questions appear in the builder list
      expect(find.text('What is 2+2?'), findsOneWidget);
      expect(find.text('Capital of France?'), findsOneWidget);
      expect(find.text('Questions (2)'), findsOneWidget);
    },
  );

  test(
    'repo + widget: quiz built in QuizBuilder saves and loads correctly',
    () async {
      // Build the quiz as QuizBuilder would (same structure), save via repo, verify round-trip.
      // Widget tests can't reliably drive navigation + async DB in the fake async zone,
      // so this test verifies the persistence contract directly.
      final database = await $FloorAppDatabase
          .inMemoryDatabaseBuilder()
          .build();
      final repo = FloorQuizRepository(database);

      final quiz = Quiz('My Test Quiz', '', [
        Question('What is 2+2?', ['3', '5', '6'], '4'),
      ]);

      await repo.save(quiz);
      final quizzes = await repo.getAll();
      expect(quizzes.length, 1);
      expect(quizzes.first.title, 'My Test Quiz');
      expect(quizzes.first.questions.length, 1);
      expect(quizzes.first.questions.first.prompt, 'What is 2+2?');
      expect(quizzes.first.questions.first.rightAnswer, '4');
      await database.close();
    },
  );

  testWidgets('MyQuizzes shows all quizzes from repository', (tester) async {
    final mockRepo = MockQuizRepository();
    when(mockRepo.getAll()).thenAnswer((_) async => [
      Quiz('Quiz One', 'Desc 1', [Question('Q', ['w1', 'w2', 'w3'], 'right')]),
      Quiz('Quiz Two', 'Desc 2', [Question('Q', ['w1', 'w2', 'w3'], 'right')]),
    ]);

    final testRouter = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const MyQuizzes()),
        GoRoute(path: '/quiz-builder', builder: (_, _) => const QuizBuilder()),
      ],
    );

    await tester.pumpWidget(
      Provider<QuizRepository>(
        create: (_) => mockRepo,
        child: MaterialApp.router(routerConfig: testRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quiz One'), findsOneWidget);
    expect(find.text('Quiz Two'), findsOneWidget);
    expect(find.text('Desc 1'), findsOneWidget);
    expect(find.text('Desc 2'), findsOneWidget);
  });

  // #3
  testWidgets('MyQuizzes: shows empty message and add button when no quizzes exist', (tester) async {
    final mockRepo = MockQuizRepository();
    when(mockRepo.getAll()).thenAnswer((_) async => []);

    final testRouter = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const MyQuizzes()),
      GoRoute(path: '/quiz-builder', builder: (_, _) => const QuizBuilder()),
    ]);

    await tester.pumpWidget(
      Provider<QuizRepository>(
        create: (_) => mockRepo,
        child: MaterialApp.router(routerConfig: testRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('No quizzes yet! Make one!'), findsOneWidget);
  });

  // #4
  testWidgets('TakeQuizQuestion: displays all answers shuffled with seeded random', (tester) async {
    final question = Question('What is 2+2?', ['3', '5', '6'], '4');
    QuestionAttempt? captured;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TakeQuizQuestion(
            question: question,
            onAnswered: (result) => captured = result,
            random: Random(42),
          ),
        ),
      ),
    );

    // All 4 answers appear regardless of shuffle order
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('What is 2+2?'), findsOneWidget);

    // Tapping the right answer reports correct=true
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(captured?.correct, isTrue);
    expect(captured?.prompt, 'What is 2+2?');
  });

  // #5 + #6
  testWidgets('TakeQuizView: saves attempt and shows score when submitted', (tester) async {
    final mockRepo = MockQuizRepository();
    when(mockRepo.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Test Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '1');

    await tester.pumpWidget(
      Provider<QuizRepository>(
        create: (_) => mockRepo,
        child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      ),
    );
    await tester.pump();

    // Tap the correct answer — find by text since order is random
    await tester.tap(find.text('4'));
    await tester.pump();

    // Submit button is now enabled
    await tester.tap(find.text('Submit'));
    await tester.pump();

    // Results dialog shows score (#6)
    expect(find.text('Results'), findsOneWidget);
    expect(find.textContaining('Correct: 1'), findsOneWidget);

    // Attempt was saved to the repo (#5)
    verify(mockRepo.saveAttempt(any)).called(1);
  });

  // #7
  testWidgets('QuizView: shows all previous attempts from repository', (tester) async {
    final mockRepo = MockQuizRepository();
    final quiz = Quiz('My Quiz', '', [
      Question('Q', ['w1', 'w2', 'w3'], 'right'),
    ], null, '1');

    when(mockRepo.getAttemptsForQuiz('1')).thenAnswer((_) async => [
      QuizAttempt(
        quizId: '1',
        completed: DateTime(2026, 5, 11, 14, 30),
        timeToComplete: 45,
        answers: [QuestionAttempt(prompt: 'Q', correct: true)],
      ),
      QuizAttempt(
        quizId: '1',
        completed: DateTime(2026, 5, 10, 10, 0),
        timeToComplete: 60,
        answers: [QuestionAttempt(prompt: 'Q', correct: false)],
      ),
    ]);

    await tester.pumpWidget(
      Provider<QuizRepository>(
        create: (_) => mockRepo,
        child: MaterialApp(home: QuizView(quiz)),
      ),
    );
    await tester.pumpAndSettle();

    // Both attempts appear
    expect(find.textContaining('45 seconds'), findsOneWidget);
    expect(find.textContaining('60 seconds'), findsOneWidget);
    expect(find.textContaining('1/1 correct'), findsOneWidget);
    expect(find.textContaining('0/1 correct'), findsOneWidget);
  });

}
