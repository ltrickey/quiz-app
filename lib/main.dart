import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/dataconnect_generated/generated.dart';
import 'package:quiz_app/router.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      // These are emulator-only placeholder values — no real Firebase project is used.
      // apiKey must start with "AIzaSy" and appId must match Firebase's ID format;
      // the Android SDK validates the shape even in emulator mode.
      apiKey: 'AIzaSy000000000000000000000000000000000',
      appId: '1:000000000000:android:0000000000000000000000',
      messagingSenderId: '000000000000',
      projectId: 'demo-quiz-app',
    ),
  );

  // Point auth at the local emulator (port matches firebase.json).
  // Override EMULATOR_HOST when testing on a physical device:
  //   flutter run --dart-define-from-file=local.env
  const emulatorHost =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: 'localhost');
  await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);

  // Point Data Connect at the local emulator (port 9399 from firebase.json).
  final connector = QuizConnector.instance;
  connector.dataConnect.useDataConnectEmulator(emulatorHost, 9399);

  // Point Cloud Functions at the local emulator (port 5001 from firebase.json).
  FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);

  final database = await AppDatabase.getInstance();
  final localRepo = FloorQuizRepository(database);
  final remoteRepo = DataConnectQuizRepository(connector);

  runApp(
    MultiProvider(
      providers: [
        Provider<QuizRepository>(create: (_) => localRepo),
        Provider<DataConnectQuizRepository>(create: (_) => remoteRepo),
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Quiz App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: router,
    );
  }
}
