// QuestionEntity — flat, maps to a questions table
import 'package:floor/floor.dart';


@Entity(tableName: 'questions')
class QuestionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int quizId;  // foreign key back to QuizEntity
  final String prompt;
  final String rightAnswer;
  final String wrongAnswers;

// JSON-encoded, needs a TypeConverter
  QuestionEntity({required this.id, required this.quizId, required this.prompt, required this.rightAnswer, required this.wrongAnswers});  
}