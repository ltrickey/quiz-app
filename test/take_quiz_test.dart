library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/take_quiz_question.dart';
import 'package:quiz_app/take_quiz_view.dart';

import 'test_helpers.dart';

void main() {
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

  testWidgets('TakeQuizView: cloud quiz saves attempt to cloud repo',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, cloudId);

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

  testWidgets('TakeQuizView: shows timer bar when quiz has a time limit',
      (tester) async {
    final (local, cloud) = makeMocks();
    when(local.saveAttempt(any)).thenAnswer((_) async {});

    final quiz = Quiz('Timed Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], 60, '1');

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: TakeQuizView(quiz: quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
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

  testWidgets(
      'TakeQuizView: results dialog does not show star rating for local quiz',
      (tester) async {
    final (local, cloud) = makeMocks();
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
    final (local, cloud) = makeMocks();
    when(cloud.saveAttempt(any)).thenAnswer((_) async {});
    when(cloud.rateQuiz(any, any)).thenAnswer((_) async {});

    final quiz = Quiz('Cloud Quiz', '', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
    ], null, cloudId);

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

    await tester.tap(find.byIcon(Icons.star_border).at(2));
    await tester.pumpAndSettle();

    verify(cloud.rateQuiz(any, any)).called(1);
  });
}
