/// Repository contract tests for FloorQuizRepository.
///
/// These use a real in-memory SQLite database (no mocks) to verify the full
/// persistence contract: save/load round-trips, ID assignment, and attempt
/// recording. They do NOT load the app UI — see integration_test/ for that.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase database;
  late FloorQuizRepository repo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = await $FloorAppDatabase.inMemoryDatabaseBuilder().build();
    repo = FloorQuizRepository(database);
  });

  tearDown(() async => database.close());

  // ---------------------------------------------------------------------------
  // Quiz persistence
  // ---------------------------------------------------------------------------

  test('save and getAll: quiz with questions round-trips correctly', () async {
    await repo.save(Quiz('Test', 'Desc', [
      Question('What is 2+2?', ['3', '5', '6'], '4'),
      Question('Capital of France?', ['London', 'Berlin', 'Rome'], 'Paris'),
    ]));

    final quizzes = await repo.getAll();
    expect(quizzes.length, 1);
    expect(quizzes.first.title, 'Test');
    expect(quizzes.first.description, 'Desc');
    expect(quizzes.first.questions.length, 2);
    expect(quizzes.first.questions[0].prompt, 'What is 2+2?');
    expect(quizzes.first.questions[0].rightAnswer, '4');
    expect(quizzes.first.questions[1].prompt, 'Capital of France?');
    expect(quizzes.first.questions[1].rightAnswer, 'Paris');
  });

  test('save multiple quizzes: getAll returns all', () async {
    await repo.save(Quiz('Quiz A', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    await repo.save(Quiz('Quiz B', '', [Question('Q', ['a', 'b', 'c'], 'right')]));

    final quizzes = await repo.getAll();
    expect(quizzes.length, 2);
    expect(quizzes.map((q) => q.title), containsAll(['Quiz A', 'Quiz B']));
  });

  test('save assigns an integer string ID (local quiz distinguisher)', () async {
    await repo.save(Quiz('Q', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    final id = (await repo.getAll()).first.id!;
    expect(int.tryParse(id), isNotNull);
  });

  test('getById returns the matching quiz', () async {
    await repo.save(Quiz('Findable', 'desc',
        [Question('Q', ['a', 'b', 'c'], 'right')]));
    final id = (await repo.getAll()).first.id!;

    final found = await repo.getById(id);
    expect(found?.title, 'Findable');
  });

  test('getById returns null for unknown ID', () async {
    expect(await repo.getById('9999'), isNull);
  });

  test('createdBy is null for locally saved quizzes', () async {
    await repo.save(Quiz('Local', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    final quiz = (await repo.getAll()).first;
    expect(quiz.createdBy, isNull);
  });

  // ---------------------------------------------------------------------------
  // Attempt persistence
  // ---------------------------------------------------------------------------

  test('saveAttempt and getAttemptsForQuiz: attempt round-trips correctly', () async {
    await repo.save(Quiz('Quiz', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    final id = (await repo.getAll()).first.id!;

    await repo.saveAttempt(QuizAttempt(
      quizId: id,
      completed: DateTime(2026, 5, 26, 12, 0),
      timeToComplete: 42,
      answers: [QuestionAttempt(prompt: 'Q', correct: true)],
    ));

    final attempts = await repo.getAttemptsForQuiz(id);
    expect(attempts.length, 1);
    expect(attempts.first.timeToComplete, 42);
    expect(attempts.first.answers.first.prompt, 'Q');
    expect(attempts.first.answers.first.correct, isTrue);
  });

  test('getAttemptsForQuiz returns empty list when no attempts exist', () async {
    await repo.save(Quiz('Quiz', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    final id = (await repo.getAll()).first.id!;
    expect(await repo.getAttemptsForQuiz(id), isEmpty);
  });

  test('multiple attempts are all returned', () async {
    await repo.save(Quiz('Quiz', '', [Question('Q', ['a', 'b', 'c'], 'right')]));
    final id = (await repo.getAll()).first.id!;

    await repo.saveAttempt(QuizAttempt(
      quizId: id,
      completed: DateTime(2026, 5, 26),
      timeToComplete: 10,
      answers: [QuestionAttempt(prompt: 'Q', correct: false)],
    ));
    await repo.saveAttempt(QuizAttempt(
      quizId: id,
      completed: DateTime(2026, 5, 27),
      timeToComplete: 20,
      answers: [QuestionAttempt(prompt: 'Q', correct: true)],
    ));

    final attempts = await repo.getAttemptsForQuiz(id);
    expect(attempts.length, 2);
    expect(attempts.map((a) => a.timeToComplete), containsAll([10, 20]));
  });
}
