import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz_attempt_entity.dart';
import 'package:quiz_app/data/question_attempt_entity.dart';

class QuizAttemptMapper {
  static QuizAttempt toDomain(
    QuizAttemptEntity entity,
    List<QuestionAttemptEntity> questionAttempts,
  ) => QuizAttempt(
    completed: entity.finishTime,
    timeToComplete: entity.secondsToFinish,
    answers: questionAttempts.map(_questionToDomain).toList(),
  );

  static QuizAttemptEntity fromDomain(QuizAttempt attempt, int quizId) => QuizAttemptEntity(
    id: null,
    quizId: quizId,
    finishTime: attempt.completed,
    secondsToFinish: attempt.timeToComplete,
    numCorrect: attempt.answers.where((q) => q.correct).length,
    numTotal: attempt.answers.length,
  );

  static List<QuestionAttemptEntity> questionsFromDomain(
    QuizAttempt attempt,
    int quizAttemptId,
  ) => attempt.answers.map((q) => QuestionAttemptEntity(
    id: null,
    quizAttemptId: quizAttemptId,
    prompt: q.prompt,
    correct: q.correct,
  )).toList();

  static QuestionAttempt _questionToDomain(QuestionAttemptEntity entity) => QuestionAttempt(
    prompt: entity.prompt,
    correct: entity.correct,
  );
}
