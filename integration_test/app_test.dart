/// Full-app integration tests.
///
/// These tests launch the real app — real Floor database, real Firebase Auth,
/// real Data Connect — and drive it like a user would.
///
/// Prerequisites (must be running before executing these tests):
///   firebase emulators:start
///
/// Run with:
///   flutter test integration_test/app_test.dart \
///     --dart-define=EMULATOR_HOST=localhost   # or 10.0.2.2 on Android emulator
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/dataconnect_generated/generated.dart';
import 'package:quiz_app/router.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late FloorQuizRepository localRepo;
  late DataConnectQuizRepository cloudRepo;

  const emulatorHost =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: 'localhost');

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'local',
        appId: 'local',
        messagingSenderId: 'local',
        projectId: 'local',
      ),
    );
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);

    final connector = QuizConnector.instance;
    connector.dataConnect.useDataConnectEmulator(emulatorHost, 9399);
    cloudRepo = DataConnectQuizRepository(connector);
  });

  setUp(() async {
    // Fresh in-memory database for each test — no leftover local quiz data.
    database = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
    localRepo = FloorQuizRepository(database);

    // Ensure the user is signed out before each test.
    await FirebaseAuth.instance.signOut();
  });

  tearDown(() async => database.close());

  /// Pumps the full app widget tree with real repositories.
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<QuizRepository>(create: (_) => localRepo),
          Provider<DataConnectQuizRepository>(create: (_) => cloudRepo),
          ChangeNotifierProvider(create: (_) => AuthNotifier()),
        ],
        child: MaterialApp.router(
          title: 'Quiz App',
          theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // ---------------------------------------------------------------------------
  // Home screen structure
  // ---------------------------------------------------------------------------

  testWidgets('home screen shows both quiz sections', (tester) async {
    await pumpApp(tester);

    expect(find.text('My Quizzes'), findsOneWidget);
    expect(find.text('Community Quizzes'), findsOneWidget);
  });

  testWidgets('empty state messages visible when no quizzes exist', (tester) async {
    await pumpApp(tester);

    expect(find.text('No local quizzes yet. Make one!'), findsOneWidget);
    // Community section may or may not have quizzes from other test runs —
    // just verify the section header rendered without crashing.
    expect(find.text('Community Quizzes'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // Auth flow
  // ---------------------------------------------------------------------------

  testWidgets('sign up: new account appears in drawer', (tester) async {
    final email =
        'test_${DateTime.now().millisecondsSinceEpoch}@example.com';
    const password = 'password123';

    await pumpApp(tester);

    // Open drawer.
    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold).first);
    scaffold.openDrawer();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), email);
    await tester.enterText(find.byType(TextField).at(1), password);
    await tester.tap(find.widgetWithText(TextButton, 'Sign Up'));
    await tester.pumpAndSettle();

    // Drawer should now show the email (no displayName set yet).
    scaffold.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text(email), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });

  testWidgets('sign in then sign out: drawer returns to signed-out state',
      (tester) async {
    final email =
        'signout_${DateTime.now().millisecondsSinceEpoch}@example.com';
    const password = 'password123';

    // Create the account first.
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email, password: password);
    await FirebaseAuth.instance.signOut();

    await pumpApp(tester);

    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold).first);
    scaffold.openDrawer();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), email);
    await tester.enterText(find.byType(TextField).at(1), password);
    await tester.tap(find.widgetWithText(TextButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Sign out.
    scaffold.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    scaffold.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Sign Out'), findsNothing);
  });

  // ---------------------------------------------------------------------------
  // Profile — username
  // ---------------------------------------------------------------------------

  testWidgets('profile: setting username updates drawer display', (tester) async {
    final email =
        'profile_${DateTime.now().millisecondsSinceEpoch}@example.com';
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email, password: 'password123');

    await pumpApp(tester);

    // Navigate to profile via drawer.
    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold).first);
    scaffold.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Set username.
    await tester.enterText(find.byType(TextField).first, 'TestUser');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    // Go back and open drawer.
    final NavigatorState navigator = tester.state(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();

    scaffold.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('TestUser'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // Local quiz creation
  // ---------------------------------------------------------------------------

  testWidgets('creating a local quiz shows it under My Quizzes', (tester) async {
    await pumpApp(tester);

    // Tap the FAB to open quiz builder.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Fill in quiz title.
    await tester.enterText(find.byType(TextField).at(0), 'My Integration Quiz');
    await tester.pump();

    // Add a question.
    await tester.tap(find.text('Add Question'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(3), 'What is 1+1?');
    await tester.enterText(find.byType(TextField).at(4), '2');
    await tester.enterText(find.byType(TextField).at(5), '1');
    await tester.enterText(find.byType(TextField).at(6), '3');
    await tester.enterText(find.byType(TextField).at(7), '4');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Save (local — toggle is off by default).
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('My Integration Quiz'), findsOneWidget);
    expect(find.text('Private'), findsOneWidget);
  });
}
