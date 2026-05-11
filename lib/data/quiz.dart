import 'package:quiz_app/data/question.dart';

class Quiz {
  /// Data Class for Quiz objects, right now thinking stateless
  /// QuizBuilder is kind of like a shopping cart - handles state
  /// At end of QuizBuilder, returns a static QuiZ Object
  /// Can be taken by a QuizTaker obj maybe?
  final int? id; // optional id because only has ID after entered into db
  final String title;
  final String description;
  final List<Question> questions;
  final int? quizTime; // optional number in seconds of how long quiz should last
  int get numQuestions => questions.length;

  const Quiz(this.title, this.description, this.questions, [this.quizTime, this.id]);
}
