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
  // Constants & factories
  // ---------------------------------------------------------------------------

  const cloudId = '0fe572f044b647eab0515e71eaf16059';

  Question simpleQuestion([String prompt = 'Q']) =>
      Question(prompt, ['w1', 'w2', 'w3'], 'right');

  // ---------------------------------------------------------------------------
  // Provider / routing helpers
  // ---------------------------------------------------------------------------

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

  GoRouter quizBuilderRouter() => GoRouter(
        initialLocation: '/quiz-builder',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Scaffold()),
          GoRoute(path: '/quiz-builder', builder: (_, _) => const QuizBuilder()),
        ],
      );

  (MockQuizRepository, MockDataConnectQuizRepository) makeMocks() =>
      (MockQuizRepository(), MockDataConnectQuizRepository());

  void stubEmpty(
      MockQuizRepository local, MockDataConnectQuizRepository cloud) {
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => []);
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    required MockQuizRepository local,
    required MockDataConnectQuizRepository cloud,
    FakeFirebaseAuth? auth,
  }) async {
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: homeRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: auth,
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
  }

  /// Pumps the home screen then opens the drawer as a signed-in user.
  /// Opening the drawer first ensures AppDrawer is in the tree before the
  /// auth stream fires, so AuthNotifier is subscribed when emitUser is called.
  Future<void> pumpHomeAndOpenDrawerSignedIn(
    WidgetTester tester, {
    required MockQuizRepository local,
    required MockDataConnectQuizRepository cloud,
    required FakeFirebaseAuth fakeAuth,
    String? displayName,
    String? email,
  }) async {
    await pumpHome(tester, local: local, cloud: cloud, auth: fakeAuth);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    fakeAuth.emitUser(FakeUser(displayName: displayName, email: email));
    await tester.pumpAndSettle();
  }

  // ---------------------------------------------------------------------------
  // isCloud extension — pure unit tests
  // ---------------------------------------------------------------------------

  test('isCloud: UUID without dashes is cloud', () {
    expect(Quiz('Q', '', [], null, cloudId).isCloud, isTrue);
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
  // QuizBuilder
  // ---------------------------------------------------------------------------

  testWidgets('QuizBuilder: Save button disabled until title + question added',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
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

  testWidgets('QuizBuilder: deleting a question removes it from the list',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    // Add a question.
    await tester.tap(find.text('Add Question'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(3), 'Capital of France?');
    await tester.enterText(find.byType(TextField).at(4), 'Paris');
    await tester.enterText(find.byType(TextField).at(5), 'London');
    await tester.enterText(find.byType(TextField).at(6), 'Berlin');
    await tester.enterText(find.byType(TextField).at(7), 'Madrid');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Capital of France?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Capital of France?'), findsNothing);
    expect(find.text('No questions yet. Add one above.'), findsOneWidget);
  });

  testWidgets('QuizBuilder: timer shows error text for value over 300',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(2), '301');
    await tester.pump();

    expect(find.text('Max 300 seconds'), findsOneWidget);
  });

  testWidgets('QuizBuilder: shows cloud/local toggle when signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    final fakeAuth = FakeFirebaseAuth();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: fakeAuth,
    ));
    await tester.pump();

    fakeAuth.emitUser(FakeUser(displayName: 'Alice'));
    await tester.pumpAndSettle();

    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('Save Locally'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // MyQuizzes — two-section layout
  // ---------------------------------------------------------------------------

  testWidgets('MyQuizzes: shows both section headers', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('My Quizzes'), findsOneWidget);
    expect(find.text('Community Quizzes'), findsOneWidget);
  });

  testWidgets('MyQuizzes: empty-state messages shown when no quizzes',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('No local quizzes yet. Make one!'), findsOneWidget);
    expect(find.text('No community quizzes yet.'), findsOneWidget);
  });

  testWidgets('MyQuizzes: local quiz appears under My Quizzes', (tester) async {
    final (local, cloud) = makeMocks();
    when(local.getAll()).thenAnswer((_) async => [
          Quiz('Local Quiz', 'local desc', [simpleQuestion()]),
        ]);
    when(cloud.getAll()).thenAnswer((_) async => []);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('Local Quiz'), findsOneWidget);
    expect(find.text('local desc'), findsOneWidget);
  });

  testWidgets('MyQuizzes: cloud quiz appears under Community Quizzes',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => [
          Quiz('Cloud Quiz', 'cloud desc', [simpleQuestion()],
              null, cloudId, null, 'alice'),
        ]);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('Cloud Quiz'), findsOneWidget);
  });

  testWidgets('MyQuizzes: loading spinner shown while cloud quizzes fetch',
      (tester) async {
    final (local, cloud) = makeMocks();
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
    final (local, cloud) = makeMocks();
    when(local.getAll())
        .thenAnswer((_) async => [Quiz('Private Quiz', 'desc', [simpleQuestion()])]);
    when(cloud.getAll()).thenAnswer((_) async => []);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('Private'), findsOneWidget);
  });

  testWidgets('MyQuizzes: cloud quiz shows creator username badge',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.getAll()).thenAnswer((_) async => []);
    when(cloud.getAll()).thenAnswer((_) async => [
          Quiz('Cloud Quiz', 'desc', [simpleQuestion()],
              null, cloudId, null, 'alice'),
        ]);
    await pumpHome(tester, local: local, cloud: cloud);

    expect(find.text('alice'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // TakeQuizQuestion
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizQuestion: all answers shown; correct tap reported',
      (tester) async {
    final question = Question('What is 2+2?', ['3', '5', '6'], '4');
    QuestionAttempt? captured;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TakeQuizQuestion(
          question: question,
          onAnswered: (r) => captured = r,
          random: Random(42),
        ),
      ),
    ));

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

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TakeQuizQuestion(
          question: question,
          onAnswered: (r) => captured = r,
          random: Random(42),
        ),
      ),
    ));

    await tester.tap(find.text('3'));
    await tester.pump();
    expect(captured?.correct, isFalse);
  });

  // ---------------------------------------------------------------------------
  // TakeQuizView
  // ---------------------------------------------------------------------------

  testWidgets('TakeQuizView: local quiz saves attempt to local repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Test Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '1');

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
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

  testWidgets('TakeQuizView: cloud quiz saves attempt to cloud repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, cloudId);

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Results'), findsOneWidget);
    verify(cloud.saveAttempt(any)).called(1);
    verifyNever(local.saveAttempt(any));
  });

  testWidgets('TakeQuizView: shows timer bar when quiz has a time limit',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Timed Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], 60, '1'); // quizTime = 60 seconds

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
    await tester.pump();

    expect(find.textContaining('Time remaining:'), findsOneWidget);
    expect(find.textContaining('60s'), findsOneWidget);
  });

  testWidgets('TakeQuizView: results dialog shows star rating for cloud quiz',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, cloudId);

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Rate this quiz:'), findsOneWidget);
  });

  testWidgets(
      'TakeQuizView: results dialog does not show star rating for local quiz',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Local Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, '1');

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Rate this quiz:'), findsNothing);
  });

  testWidgets('TakeQuizView: tapping a star calls rateQuiz on cloud repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});
    when(cloud.rateQuiz(any, any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, cloudId);

    await tester.pumpWidget(
        withProviders(child: MaterialApp(home: TakeQuizView(quiz: quiz)),
            localRepo: local, cloudRepo: cloud));
    await tester.pump();

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.star_border).at(2));
    await tester.pumpAndSettle();

    verify(cloud.rateQuiz(any, any)).called(1);
  });

  // ---------------------------------------------------------------------------
  // QuizView
  // ---------------------------------------------------------------------------

  testWidgets('QuizView: shows No attempts yet when quiz has no past attempts',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz = Quiz('My Quiz', '', [simpleQuestion()], null, '1');
    when(local.getAttemptsForQuiz('1')).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
        child: MaterialApp(home: QuizView(quiz)),
        localRepo: local, cloudRepo: cloud));
    await tester.pumpAndSettle();

    expect(find.text('No attempts yet.'), findsOneWidget);
  });

  testWidgets('QuizView: shows cloud creator badge when quiz has createdBy',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz = Quiz('Cloud Quiz', '', [simpleQuestion()],
        null, cloudId, null, 'alice');
    when(cloud.getAttemptsForQuiz(cloudId)).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
        child: MaterialApp(home: QuizView(quiz)),
        localRepo: local, cloudRepo: cloud));
    await tester.pumpAndSettle();

    expect(find.text('alice'), findsOneWidget);
  });

  testWidgets('QuizView: local quiz loads attempts from local repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz = Quiz('My Quiz', '', [simpleQuestion()], null, '1');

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
        localRepo: local, cloudRepo: cloud));
    await tester.pumpAndSettle();

    expect(find.textContaining('45 seconds'), findsOneWidget);
    expect(find.textContaining('60 seconds'), findsOneWidget);
    expect(find.textContaining('1/1 correct'), findsOneWidget);
    expect(find.textContaining('0/1 correct'), findsOneWidget);
    verifyZeroInteractions(cloud);
  });

  testWidgets('QuizView: cloud quiz loads attempts from cloud repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz = Quiz('Cloud Quiz', '', [simpleQuestion()], null, cloudId);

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
        localRepo: local, cloudRepo: cloud));
    await tester.pumpAndSettle();

    expect(find.textContaining('30 seconds'), findsOneWidget);
    verifyZeroInteractions(local);
  });

  // ---------------------------------------------------------------------------
  // AppDrawer + MenuButton
  // ---------------------------------------------------------------------------

  testWidgets(
      'AppDrawer: shows Quiz App title, My Quizzes, New Quiz when opened',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    expect(find.text('Quiz App'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'My Quizzes'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'New Quiz'), findsOneWidget);
  });

  testWidgets('AppDrawer: shows Sign In and Sign Up tiles when not signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Up'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Profile'), findsNothing);
  });

  testWidgets(
      'AppDrawer: shows display name, Profile, Sign Out when signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local, cloud: cloud, fakeAuth: fakeAuth, displayName: 'Alice');

    expect(find.text('Alice'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Profile'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign In'), findsNothing);
  });

  testWidgets('AppDrawer: shows email when signed in without display name',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local,
        cloud: cloud,
        fakeAuth: fakeAuth,
        email: 'alice@example.com');

    expect(find.text('alice@example.com'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Out closes drawer and signs user out',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local, cloud: cloud, fakeAuth: fakeAuth, displayName: 'Alice');

    await tester.tap(find.widgetWithText(ListTile, 'Sign Out'));
    await tester.pumpAndSettle();

    // Drawer is closed; signed-out tiles visible when reopened.
    await openDrawer(tester);
    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign In tile opens auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Up tile opens auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign Up'), findsWidgets);
  });

  testWidgets('AppDrawer: Cancel button dismisses auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });
}
