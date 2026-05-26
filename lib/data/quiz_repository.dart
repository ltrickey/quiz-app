import 'dart:convert';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/entity/question_attempt_entity.dart';
import 'package:quiz_app/data/entity/question_entity.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/entity/quiz_attempt_entity.dart';
import 'package:quiz_app/data/entity/quiz_entity.dart';

abstract class QuizRepository {
  // Abstract Class to make testing easier
  Future<List<Quiz>> getAll();
  Future<Quiz?> getById(String id);
  Future<void> save(Quiz quiz);
  Future<void> saveAttempt(QuizAttempt attempt);
  Future<List<QuizAttempt>> getAttemptsForQuiz(String quizId);
}

class FloorQuizRepository implements QuizRepository {
  // Takes care of mapping all data/domain objects to entities
  // and coordinating the DAOs with combination inserts (ie insert a Quiz and all its associated Questions)
  final AppDatabase _db;

  FloorQuizRepository(this._db);

  // --- Quiz mapping ---

  Quiz _quizToDomain(QuizEntity entity, List<QuestionEntity> questions) => Quiz(
    entity.title,
    entity.description,
    questions.map(_questionToDomain).toList(),
    entity.quizTime,
    entity.id?.toString(),
    entity.createdAt,
  );

  QuizEntity _quizFromDomain(Quiz quiz) => QuizEntity(
    id: null,
    title: quiz.title,
    description: quiz.description,
    quizTime: quiz.quizTime,
    createdAt: DateTime.now(),
  );

  QuestionEntity _questionFromDomain(Question question, int quizId) => QuestionEntity(
    id: null,
    quizId: quizId,
    prompt: question.prompt,
    rightAnswer: question.rightAnswer,
    wrongAnswers: jsonEncode(question.wrongAnswers),
  );

  Question _questionToDomain(QuestionEntity entity) => Question(
    entity.prompt,
    List<String>.from(jsonDecode(entity.wrongAnswers)),
    entity.rightAnswer,
  );

  // --- QuizAttempt mapping ---

  QuizAttempt _attemptToDomain(
    QuizAttemptEntity entity,
    List<QuestionAttemptEntity> questionAttempts,
  ) => QuizAttempt(
    quizId: entity.quizId.toString(),
    completed: entity.finishTime,
    timeToComplete: entity.secondsToFinish,
    answers: questionAttempts.map(_questionAttemptToDomain).toList(),
  );

  QuizAttemptEntity _attemptFromDomain(QuizAttempt attempt) => QuizAttemptEntity(
    id: null,
    quizId: int.parse(attempt.quizId),
    finishTime: attempt.completed,
    secondsToFinish: attempt.timeToComplete,
    numCorrect: attempt.answers.where((q) => q.correct).length,
    numTotal: attempt.answers.length,
  );

  QuestionAttemptEntity _questionAttemptFromDomain(
    QuestionAttempt attempt,
    int quizAttemptId,
  ) => QuestionAttemptEntity(
    id: null,
    quizAttemptId: quizAttemptId,
    prompt: attempt.prompt,
    correct: attempt.correct,
  );

  QuestionAttempt _questionAttemptToDomain(QuestionAttemptEntity entity) => QuestionAttempt(
    prompt: entity.prompt,
    correct: entity.correct,
  );

  // --- Repository methods ---

  @override
  Future<Quiz?> getById(String id) async {
    final quizEntity = await _db.quizDao.getQuizById(int.parse(id));
    if (quizEntity == null) return null;
    final questions = await _db.questionDao.getQuestionsForQuiz(quizEntity.id!);
    return _quizToDomain(quizEntity, questions);
  }

  @override
  Future<List<Quiz>> getAll() async {
    final quizEntities = await _db.quizDao.getAllQuizzes();
    return Future.wait(quizEntities.map((qe) async {
      final questions = await _db.questionDao.getQuestionsForQuiz(qe.id!);
      return _quizToDomain(qe, questions);
    }));
  }

  @override
  Future<void> save(Quiz quiz) => _db.saveQuizWithQuestions(
    _quizFromDomain(quiz),
    (quizId) => quiz.questions.map((q) => _questionFromDomain(q, quizId)).toList(),
  );

  @override
  Future<void> saveAttempt(QuizAttempt attempt) => _db.saveQuizAttemptWithAnswers(
    _attemptFromDomain(attempt),
    (quizAttemptId) => attempt.answers
        .map((q) => _questionAttemptFromDomain(q, quizAttemptId))
        .toList(),
  );

  @override
  Future<List<QuizAttempt>> getAttemptsForQuiz(String quizId) async {
    final attemptEntities = await _db.quizAttemptDao.getAttemptsForQuiz(int.parse(quizId));
    return Future.wait(attemptEntities.map((ae) async {
      final questions = await _db.questionAttemptDao.getQuestionsForAttempt(ae.id!);
      return _attemptToDomain(ae, questions);
    }));
  }
}
