library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/quiz_view.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('QuizView: shows No attempts yet when quiz has no past attempts',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz = Quiz('My Quiz', '', [simpleQuestion()], null, '1');
    when(local.getAttemptsForQuiz('1')).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: QuizView(quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.text('No attempts yet.'), findsOneWidget);
  });

  testWidgets('QuizView: shows cloud creator badge when quiz has createdBy',
      (tester) async {
    final (local, cloud) = makeMocks();
    final quiz =
        Quiz('Cloud Quiz', '', [simpleQuestion()], null, cloudId, null, 'alice');
    when(cloud.getAttemptsForQuiz(cloudId)).thenAnswer((_) async => []);

    await tester.pumpWidget(withProviders(
      child: MaterialApp(home: QuizView(quiz)),
      localRepo: local,
      cloudRepo: cloud,
    ));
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
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('30 seconds'), findsOneWidget);
    verifyZeroInteractions(local);
  });
}
