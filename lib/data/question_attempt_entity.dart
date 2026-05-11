import 'package:floor/floor.dart';

@Entity(tableName: 'questionAttempts')
class QuestionAttemptEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int quizAttemptId; // connects to quiz attempt.  Doesn't have to connect to actual question.  
  
  // like a snapshot of the quiz in the past.
  // saving only the prompt instead of questionID.  
  // In theory question could be deleted or replaced, and we don't need to link back to it.
  final String prompt; 
  final bool correct;
  

  QuestionAttemptEntity({
    required this.id,
    required this.quizAttemptId,
    required this.prompt,
    required this.correct,
  }); //whether or not this answer was correct for this question and attempt
}
