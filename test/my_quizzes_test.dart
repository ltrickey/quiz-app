library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:quiz_app/data/quiz.dart';

import 'test_helpers.dart';

void main() {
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
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([]);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('MyQuizzes: local quiz shows Private badge', (tester) async {
    final (local, cloud) = makeMocks();
    when(local.getAll()).thenAnswer((_) async => [
          Quiz('Private Quiz', 'desc', [simpleQuestion()]),
        ]);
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
}
