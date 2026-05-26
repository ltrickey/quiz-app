import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/dataconnect_generated/generated.dart';

class DataConnectQuizRepository implements QuizRepository {
  final QuizConnector _connector;

  DataConnectQuizRepository(this._connector);

  @override
  Future<List<Quiz>> getAll() async {
    final result = await _connector.listQuizzes().execute();
    return result.data.quizzes.map(_quizToDomain).toList();
  }

  @override
  Future<Quiz?> getById(String id) async {
    final result = await _connector.getQuiz(id: id).execute();
    final q = result.data.quiz;
    return q == null ? null : Quiz(
      q.title,
      q.description,
      q.questions.map((qu) => Question(qu.prompt, List<String>.from(qu.wrongAnswers), qu.rightAnswer)).toList(),
      q.quizTime,
      q.id,
      q.createdAt.toDateTime(),
      q.createdByUsername,
    );
  }

  @override
  Future<void> save(Quiz quiz) async {
    final user = FirebaseAuth.instance.currentUser!;
    final username = (user.displayName?.isNotEmpty == true)
        ? user.displayName!
        : user.email ?? 'Unknown';
    final quizResult = await _connector
        .createQuiz(title: quiz.title, description: quiz.description, createdByUsername: username)
        .quizTime(quiz.quizTime)
        .execute();
    final quizId = quizResult.data.quiz_insert.id;

    await Future.wait(quiz.questions.map((q) =>
        _connector.createQuestion(
          quizId: quizId,
          prompt: q.prompt,
          rightAnswer: q.rightAnswer,
          wrongAnswers: q.wrongAnswers,
        ).execute()));
  }

  @override
  Future<void> saveAttempt(QuizAttempt attempt) async {
    final now = attempt.completed;
    final correct = attempt.answers.where((a) => a.correct).length;
    final attemptResult = await _connector.createQuizAttempt(
      quizId: attempt.quizId,
      finishTime: Timestamp(0, now.millisecondsSinceEpoch ~/ 1000),
      secondsToFinish: attempt.timeToComplete,
      numCorrect: correct,
      numTotal: attempt.answers.length,
    ).execute();
    final attemptId = attemptResult.data.quizAttempt_insert.id;

    await Future.wait(attempt.answers.map((a) =>
        _connector.createQuestionAttempt(
          quizAttemptId: attemptId,
          prompt: a.prompt,
          correct: a.correct,
        ).execute()));
  }

  @override
  Future<List<QuizAttempt>> getAttemptsForQuiz(String quizId) async {
    final result = await _connector.getAttemptsForQuiz(quizId: quizId).execute();
    return result.data.quizAttempts.map((a) => QuizAttempt(
          quizId: quizId,
          completed: a.finishTime.toDateTime(),
          timeToComplete: a.secondsToFinish,
          answers: a.questionAttempts
              .map((qa) => QuestionAttempt(prompt: qa.prompt, correct: qa.correct))
              .toList(),
        )).toList();
  }

  Quiz _quizToDomain(ListQuizzesQuizzes q) => Quiz(
        q.title,
        q.description,
        q.questions
            .map((qu) => Question(qu.prompt, List<String>.from(qu.wrongAnswers), qu.rightAnswer))
            .toList(),
        q.quizTime,
        q.id,
        q.createdAt.toDateTime(),
        q.createdByUsername,
      );
}

// Distinguishes cloud quizzes (UUID string) from local quizzes (integer string).
extension QuizSourceExtension on Quiz {
  bool get isCloud => id != null && id!.length == 36 && id!.contains('-');
}
