import 'package:floor/floor.dart';

@Entity(tableName: 'quizzes')
class QuizEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String title;
  final String description;
  final int? quizTime;

  QuizEntity({required this.id, required this.title, required this.description, required this.quizTime});
}