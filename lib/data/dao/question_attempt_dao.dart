import 'package:floor/floor.dart';
import 'package:quiz_app/data/entity/question_attempt_entity.dart';

@dao
abstract class QuestionAttemptDao {
  @Query('SELECT * FROM questionAttempts WHERE quizAttemptId = :quizAttemptId')
  Future<List<QuestionAttemptEntity>> getQuestionsForAttempt(int quizAttemptId);
  
  // Add a questionAttempt
  @insert
  Future<int> insertQuestionAttempt(QuestionAttemptEntity questionAttempt);
}