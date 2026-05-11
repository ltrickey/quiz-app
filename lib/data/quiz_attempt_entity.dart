import 'package:floor/floor.dart';

@Entity(tableName: 'quizAttempts')
class QuizAttemptEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int quizId;
  final DateTime finishTime;
  final int secondsToFinish; 
  final int numCorrect; // number of answers correct.  
  final int numTotal; // num questions in quiz

  QuizAttemptEntity({
    required this.id,
    required this.quizId,
    required this.finishTime,
    required this.secondsToFinish,
    required this.numCorrect,
    required this.numTotal,
  });
}
