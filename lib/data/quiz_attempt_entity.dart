import 'package:floor/floor.dart';

@Entity(tableName: 'quizAttempts')
class QuizAttemptEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int quizId;
  final DateTime finishTime;
  final int secondsToFinish; // do we always save this? even if no time set
  /// instead of saving all the entities here, save in separate table
  /// the combination primary key would be attemptID + question ID

  QuizAttemptEntity({
    required this.id,
    required this.quizId,
    required this.finishTime,
    required this.secondsToFinish,
  });
}
