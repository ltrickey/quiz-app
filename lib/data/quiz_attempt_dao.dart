import 'package:floor/floor.dart';
import 'package:quiz_app/data/quiz_attempt_entity.dart';

@dao
abstract class QuizAttemptDao {
  // get all questionAttempts for a quizAttempt
  @Query('SELECT * FROM quizAttempts WHERE quizAttemptId = :quizAttemptId')
  Future<List<QuizAttemptEntity>> getQuizAttempt(int quizAttemptId);
  
  // Add a questionAttempt
  @insert
  Future<int> insertQuizAttempt(QuizAttemptEntity questionAttempt);
}

