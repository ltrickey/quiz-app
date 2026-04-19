import 'package:quiz_app/question.dart';

class Quiz {
  /// Data Class for Quiz objects, right now thinking stateless
  /// QuizBuilder is kind of like a shopping cart - handles state
  /// At end of QuizBuilder, returns a static QuiZ Object
  /// Can be taken by a QuizTaker obj maybe?
  final String title;
  final String description;
  final List<Question> _questions;

  int get numQuestions => _questions.length;

  const Quiz(this.title, this.description, this._questions);
}
