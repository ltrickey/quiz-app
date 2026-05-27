/// Widget and unit tests.
///
/// All external dependencies (repositories, Firebase auth) are mocked or faked.
/// No network calls, no database writes, no emulators required.
///
/// After changing @GenerateMocks, regenerate mocks with:
///   dart run build_runner build --delete-conflicting-outputs
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/data/quiz_stats.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_view.dart';
import 'package:quiz_app/take_quiz_question.dart';
import 'package:quiz_app/take_quiz_view.dart';
import 'package:quiz_app/widgets/app_drawer.dart';

import 'test_helpers.dart';
import 'widget_test.mocks.dart';

@GenerateMocks([QuizRepository, DataConnectQuizRepository])
void main() {
  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Wraps [child] with the three providers every screen needs.
  ///
  /// Pass [auth] to retain a reference to the fake for emitting auth state
  /// changes after the widget tree is built.
  Widget withProviders({
    required Widget child,
    required MockQuizRepository localRepo,
    required MockDataConnectQuizRepository cloudRepo,
    FakeFirebaseAuth? auth,
  }) {
    final fakeAuth = auth ?? FakeFirebaseAuth();
    return MultiProvider(
      providers: [
        Provider<QuizRepository>(create: (_) => localRepo),
        Provider<DataConnectQuizRepository>(create: (_) => cloudRepo),
        ChangeNotifierProvider<AuthNotifier>(
            create: (_) => AuthNotifier(auth: fakeAuth)),
      ],
      child: child,
    );
  }

  GoRouter homeRouter() => GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const MyQuizzes()),
        GoRoute(path: '/quiz-builder', builder: (_, _) => const QuizBuilder()),
        GoRoute(path: '/quiz', builder: (_, s) => QuizView(s.extra as Quiz)),
      ]);

  // ---------------------------------------------------------------------------
  // isCloud extension — pure unit tests, no widgets
  // ---------------------------------------------------------------------------

  test('isCloud: UUID without dashes is cloud', () {
    expect(
      Quiz('Q', '', [], null, '0fe572f044b647eab0515e71eaf16059').isCloud,
      isTrue,
    );
  });

  test('isCloud: UUID with dashes is cloud', () {
    expect(
      Quiz('Q', '', [], null, '0fe572f0-44b6-47ea-b051-5e71eaf16059').isCloud,
      isTrue,
    );
  });

  test('isCloud: integer string ID is local', () {
    expect(Quiz('Q', '', [], null, '42').isCloud, isFalse);
  });

  test('isCloud: null ID is local', () {
    expect(Quiz('Q', '', []).isCloud, isFalse);
  });

  // ---------------------------------------------------------------------------
  // QuizBuilder
  // ---------------------------------------------------------------------------

  testWidgets('QuizBuilder: Save button disabled until title + question added',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final router = GoRouter(
      initialLocation: '/quiz-builder',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/quiz-builder', builder: (_, _) => const QuizBuilder()),
      ],
    );
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: router),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).at(0), 'My Test Quiz');
    await tester.pump();
    // Still disabled — no questions yet.
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNull,
    );

    // Add one question.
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

    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNotNull,
    );
  });

  // ---------------------------------------------------------------------------
  // MyQuizzes — two-section layout
  // ---------------------------------------------------------------------------

  testWidgets('MyQuizzes: shows both section headers', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('My Quizzes'), findsOneWidget);
    expect(find.text('Community Quizzes'), findsOneWidget);
  });

  testWidgets('MyQuizzes: empty-state messages shown when no quizzes', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('No local quizzes yet. Make one!'), findsOneWidget);
    expect(find.text('No community quizzes yet.'), findsOneWidget);
  });

  testWidgets('MyQuizzes: local quiz appears under My Quizzes', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => [
          Quiz('Local Quiz', 'local desc',
              [Question('Q', ['w1', 'w2', 'w3'], 'right')]),
        ]);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Local Quiz'), findsOneWidget);
    expect(find.text('local desc'), findsOneWidget);
  });

  testWidgets('MyQuizzes: cloud quiz appears under Community Quizzes',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => [
          Quiz('Cloud Quiz', 'cloud desc',
              [Question('Q', ['w1', 'w2', 'w3'], 'right')],
              null, '0fe572f044b647eab0515e71eaf16059', null, 'alice'),
        ]);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Cloud Quiz'), findsOneWidget);
  });

  testWidgets('MyQuizzes: loading spinner shown while cloud quizzes fetch',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final completer = Completer<List<Quiz>>();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) => completer.future);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump(); // start build
    await tester.pump(); // let local load settle

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([]);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('MyQuizzes: local quiz shows Private badge', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => [
          Quiz('Private Quiz', 'desc',
              [Question('Q', ['w1', 'w2', 'w3'], 'right')]),
        ]);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('MyQuizzes: cloud quiz shows creator username badge', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => [
          Quiz('Cloud Quiz', 'desc',
              [Question('Q', ['w1', 'w2', 'w3'], 'right')],
              null, '0fe572f044b647eab0515e71eaf16059', null, 'alice'),
        ]);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('alice'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // TakeQuizQuestion
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizQuestion: all answers shown; correct tap reported',
      (tester) async {
    final question = Question('What is 2+2?', ['3', '5', '6'], '4');
    QuestionAttempt? captured;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TakeQuizQuestion(
            question: question,
            onAnswered: (r) => captured = r,
            random: Random(42),
          ),
        ),
      ),
    );

    for (final answer in ['3', '4', '5', '6']) {
      expect(find.text(answer), findsOneWidget);
    }
    expect(find.text('What is 2+2?'), findsOneWidget);

    await tester.tap(find.text('4'));
    await tester.pump();
    expect(captured?.correct, isTrue);
    expect(captured?.prompt, 'What is 2+2?');
  });

  testWidgets('TakeQuizQuestion: wrong answer reported as incorrect',
      (tester) async {
    final question = Question('What is 2+2?', ['3', '5', '6'], '4');
    QuestionAttempt? captured;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TakeQuizQuestion(
            question: question,
            onAnswered: (r) => captured = r,
            random: Random(42),
          ),
        ),
      ),
    );

    await tester.tap(find.text('3'));
    await tester.pump();
    expect(captured?.correct, isFalse);
  });

  // ---------------------------------------------------------------------------
  // TakeQuizView — local quiz routes to local repo
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizView: local quiz saves attempt to local repo', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Test Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '1'); // integer ID → local

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Results'), findsOneWidget);
    expect(find.textContaining('Correct: 1'), findsOneWidget);
    verify(local.saveAttempt(any)).called(1);
    verifyNever(cloud.saveAttempt(any));
  });

  // ---------------------------------------------------------------------------
  // TakeQuizView — cloud quiz routes to cloud repo
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizView: cloud quiz saves attempt to cloud repo', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '0fe572f044b647eab0515e71eaf16059'); // UUID → cloud

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Results'), findsOneWidget);
    verify(cloud.saveAttempt(any)).called(1);
    verifyNever(local.saveAttempt(any));
  });

  // ---------------------------------------------------------------------------
  // TakeQuizView — star rating in results dialog
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizView: results dialog shows star rating for cloud quiz',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '0fe572f044b647eab0515e71eaf16059');

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Rate this quiz:'), findsOneWidget);
  });

  testWidgets('TakeQuizView: results dialog does not show star rating for local quiz',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Local Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '1');

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Rate this quiz:'), findsNothing);
  });

  testWidgets('TakeQuizView: tapping a star calls rateQuiz on cloud repo',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});
    when(cloud.rateQuiz(any, any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '0fe572f044b647eab0515e71eaf16059');

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    // Tap the third star (rating = 3).
    final stars = find.byIcon(Icons.star_border);
    await tester.tap(stars.at(2));
    await tester.pumpAndSettle();

    verify(cloud.rateQuiz(any, any)).called(1);
  });

  // ---------------------------------------------------------------------------
  // QuizView — local quiz loads attempts from local repo
  // ---------------------------------------------------------------------------

  testWidgets('QuizView: local quiz loads attempts from local repo', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final quiz = Quiz('My Quiz', '', [
      Question('Q', ['w1', 'w2', 'w3'], 'right'),
    ], null, '1');

    when(local.getAttemptsForQuiz('1')).thenAnswer((_) async => [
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

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: QuizView(quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('45 seconds'), findsOneWidget);
    expect(find.textContaining('60 seconds'), findsOneWidget);
    expect(find.textContaining('1/1 correct'), findsOneWidget);
    expect(find.textContaining('0/1 correct'), findsOneWidget);
    verifyZeroInteractions(cloud);
  });

  // ---------------------------------------------------------------------------
  // QuizView — cloud quiz loads attempts from cloud repo
  // ---------------------------------------------------------------------------

  testWidgets('QuizView: cloud quiz loads attempts from cloud repo', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    const cloudId = '0fe572f044b647eab0515e71eaf16059';
    final quiz = Quiz('Cloud Quiz', '',
        [Question('Q', ['w1', 'w2', 'w3'], 'right')], null, cloudId);

    when(cloud.getAttemptsForQuiz(cloudId)).thenAnswer((_) async => [
          QuizAttempt(
            quizId: cloudId,
            completed: DateTime(2026, 5, 11, 14, 30),
            timeToComplete: 30,
            answers: [QuestionAttempt(prompt: 'Q', correct: true)],
          ),
        ]);

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: QuizView(quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('30 seconds'), findsOneWidget);
    verifyZeroInteractions(local);
  });

  // ---------------------------------------------------------------------------
  // QuizStats — data class
  // ---------------------------------------------------------------------------

  test('QuizStats: constructs with required and optional fields', () {
    final stats = QuizStats(
      id: '1',
      title: 'Test Quiz',
      createdAt: DateTime(2026, 1, 1),
      attemptCount: 5,
      avgScore: 0.8,
      avgRating: 4.2,
    );
    expect(stats.id, '1');
    expect(stats.title, 'Test Quiz');
    expect(stats.attemptCount, 5);
    expect(stats.avgScore, 0.8);
    expect(stats.avgRating, 4.2);
  });

  test('QuizStats: optional fields default to null', () {
    final stats = QuizStats(
      id: '2',
      title: 'Empty',
      createdAt: DateTime(2026, 1, 1),
      attemptCount: 0,
    );
    expect(stats.avgScore, isNull);
    expect(stats.avgRating, isNull);
  });

  // ---------------------------------------------------------------------------
  // AppDrawer + MenuButton
  // ---------------------------------------------------------------------------

  testWidgets('AppDrawer: shows Quiz App title, My Quizzes, New Quiz when opened',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    // MenuButton tap also covers the openDrawer() line in menu_button.dart
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Quiz App'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'My Quizzes'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'New Quiz'), findsOneWidget);
  });

  testWidgets('AppDrawer: shows Sign In and Sign Up tiles when not signed in',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Up'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Profile'), findsNothing);
  });

  testWidgets('AppDrawer: shows display name, Profile, Sign Out when signed in',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final fakeAuth = FakeFirebaseAuth();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: fakeAuth,
    ));
    await tester.pumpAndSettle();

    // Open drawer first so AppDrawer is built and AuthNotifier is subscribed.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();

    fakeAuth.emitUser(FakeUser(displayName: 'Alice'));
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Profile'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign In'), findsNothing);
  });

  testWidgets('AppDrawer: shows email when signed in without display name',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final fakeAuth = FakeFirebaseAuth();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: fakeAuth,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();

    fakeAuth.emitUser(FakeUser(email: 'alice@example.com'));
    await tester.pumpAndSettle();

    expect(find.text('alice@example.com'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Out closes drawer and signs user out',
      (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    final fakeAuth = FakeFirebaseAuth();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: fakeAuth,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    fakeAuth.emitUser(FakeUser(displayName: 'Alice'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Sign Out'));
    await tester.pumpAndSettle();

    // Drawer is closed; signed-out tiles now visible when drawer reopened.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign In tile opens auth dialog', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Up tile opens auth dialog', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign Up'), findsWidgets);
  });

  testWidgets('AppDrawer: Cancel button dismisses auth dialog', (tester) async {
    final local = MockQuizRepository();
    final cloud = MockDataConnectQuizRepository();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });
}
