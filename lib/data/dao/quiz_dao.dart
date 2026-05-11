import 'package:floor/floor.dart';
import 'package:quiz_app/data/entity/quiz_entity.dart';

@dao
abstract class QuizDao {
  @Query('SELECT * FROM quizzes ORDER BY createdAt DESC')
  Future<List<QuizEntity>> getAllQuizzes();
  
  @Query('SELECT * FROM quizzes WHERE id = :id')
  Future<QuizEntity?> getQuizById(int id);

  @insert
  Future<int> insertQuiz(QuizEntity quiz);
}