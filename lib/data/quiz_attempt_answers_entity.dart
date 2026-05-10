import 'package:floor/floor.dart';

@Entity(tableName: 'quizAttemptAnswers')
class QuizAttemptAnswersEntity {
  ///Composite primary key of quizAttemptId and questionId
  @PrimaryKey()
  final int quizAttemptId;
  @PrimaryKey()
  final int questionId;

  final bool correct; // Was this question answered correctly for this attempt?

  QuizAttemptAnswersEntity({required this.quizAttemptId, required this.questionId, required this.correct}); //whether or not this answer was correct for this question and attempt
}