import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/database.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_mapper.dart';

abstract class QuizRepository {
  Future<List<Quiz>> getAll();
  Future<Quiz?> getById(int id);
  Future<void> save(Quiz quiz);
  Future<void> saveQuizAttempt(); //Quiz Attempt?

  Future<List<QuizAttempt>> getAttemptsForQuiz(int quizId);
  Future<List<QuestionAttempt>> getQuestionAttemptsForQuizAttempt(int quizAttemptId);
}

class FloorQuizRepository implements QuizRepository {
  final AppDatabase _db;

  FloorQuizRepository(this._db);

  @override
  Future<Quiz?> getById(int id) async {
    final quizEntity = await _db.quizDao.getQuizById(id);
    if (quizEntity == null) return null;
    final questions = await _db.questionDao.getQuestionsForQuiz(quizEntity.id!);
    return QuizMapper.toDomain(quizEntity, questions);
  }

  @override
  Future<List<Quiz>> getAll() async {
    final quizEntities = await _db.quizDao.getAllQuizzes();
    return Future.wait(quizEntities.map((qe) async {
      final questions = await _db.questionDao.getQuestionsForQuiz(qe.id!);
      return QuizMapper.toDomain(qe, questions);
    }));
  }

  @override
  Future<void> save(Quiz quiz) => _db.saveQuizWithQuestions(quiz);
 
}