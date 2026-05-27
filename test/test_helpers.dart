import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/my_quizzes.dart';
import 'package:quiz_app/quiz_builder.dart';
import 'package:quiz_app/quiz_view.dart';

import 'widget_test.mocks.dart';

// ---------------------------------------------------------------------------
// Constants & factories
// ---------------------------------------------------------------------------

const cloudId = '0fe572f044b647eab0515e71eaf16059';

Question simpleQuestion([String prompt = 'Q']) =>
    Question(prompt, ['w1', 'w2', 'w3'], 'right');

// ---------------------------------------------------------------------------
// Mock helpers
// ---------------------------------------------------------------------------

(MockQuizRepository, MockDataConnectQuizRepository) makeMocks() =>
    (MockQuizRepository(), MockDataConnectQuizRepository());

void stubEmpty(
    MockQuizRepository local, MockDataConnectQuizRepository cloud) {
  when(local.getAll()).thenAnswer((_) async => []);
  when(cloud.getAll()).thenAnswer((_) async => []);
}

// ---------------------------------------------------------------------------
// Provider / routing helpers
// ---------------------------------------------------------------------------

Widget withProviders({
  required Widget child,
  required QuizRepository localRepo,
  required DataConnectQuizRepository cloudRepo,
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

Future<void> pumpHome(
  WidgetTester tester, {
  required QuizRepository local,
  required DataConnectQuizRepository cloud,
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
  required QuizRepository local,
  required DataConnectQuizRepository cloud,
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
// FakeFirebaseAuth
// ---------------------------------------------------------------------------

/// Fake FirebaseAuth that uses a StreamController so tests can control
/// auth state without touching the Firebase platform plugin.
class FakeFirebaseAuth extends Fake implements FirebaseAuth {
  final _controller = StreamController<User?>.broadcast();
  User? _currentUser;

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  Stream<User?> userChanges() => _controller.stream;

  @override
  User? get currentUser => _currentUser;

  /// Emits [user] as the signed-in user (or null to sign out).
  void emitUser(User? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<void> signOut() async => emitUser(null);

  @override
  Future<UserCredential> signInWithEmailAndPassword(
          {required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> createUserWithEmailAndPassword(
          {required String email, required String password}) =>
      throw UnimplementedError();

  void dispose() => _controller.close();
}

/// Fake User with mutable displayName so updateDisplayName can be verified.
class FakeUser extends Fake implements User {
  String? _displayName;
  @override
  String? get displayName => _displayName;

  final String? _email;
  @override
  String? get email => _email;

  FakeUser({String? displayName, String? email})
      : _displayName = displayName,
        _email = email;

  @override
  Future<void> updateDisplayName(String? displayName) async {
    _displayName = displayName;
  }

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async => 'fake-token';
}
