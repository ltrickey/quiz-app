import 'package:floor/floor.dart';
import 'package:quiz_app/data/entity/quiz_attempt_entity.dart';

@dao
abstract class QuizAttemptDao {
  @Query('SELECT * FROM quizAttempts WHERE quizId = :quizId ORDER BY finishTime DESC')
  Future<List<QuizAttemptEntity>> getAttemptsForQuiz(int quizId);
  
  // Add a questionAttempt
  @insert
  Future<int> insertQuizAttempt(QuizAttemptEntity questionAttempt);
}

