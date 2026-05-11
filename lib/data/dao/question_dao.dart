import 'package:floor/floor.dart';
import 'package:quiz_app/data/entity/question_entity.dart';

@dao
abstract class QuestionDao {
  @Query('SELECT * FROM questions WHERE quizId = :quizId')
  Future<List<QuestionEntity>> getQuestionsForQuiz(int quizId);
  
  @Query('SELECT * FROM questions WHERE id = :id')
  Future<QuestionEntity?> getQuestionById(int id);

  @insert
  Future<int> insertQuestion(QuestionEntity question);
}