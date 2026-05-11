import 'package:floor/floor.dart';
import 'package:quiz_app/data/question_attempt_entity.dart';

@dao
abstract class QuestionAttemptDao {
  // get all questionAttempts for a quizAttempt
  @Query('SELECT * FROM questionAttempts WHERE quizAttemptId = :quizAttemptId')
  Future<List<QuestionAttemptEntity>> getQuestionAttemptsFromAQuizAttempt(int quizAttemptId);
  
  // Add a questionAttempt
  @insert
  Future<int> insertQuestionAttempt(QuestionAttemptEntity questionAttempt);
}