import 'package:quiz_app/data/question_attempt.dart';

class QuizAttempt {
  /// data class for holding info about quiz attempt that will be displayed
  /// Create a view that lets users see their past results from taking a quiz,
  /// ordered from most to least recent attempt. By default,
  /// each attempt should only show when the attempt was made, how much time
  /// the user took on that attempt, and the user's score (X / Y and/or %),
  ///
  /// but also provide a way for the user to see the details of a particular attempt.
  /// The details should show the prompt for each question and whether the user got
  /// that question right (but not the answer).
  final DateTime completed;
  final int timeToComplete; // in seconds, how long it took the user to complete
  // for each question - Right/Wrong
  final List<QuestionAttempt> answers;
  final String quizId;

  QuizAttempt({
    required this.completed,
    required this.timeToComplete,
    required this.answers,
    required this.quizId,
  });
}
