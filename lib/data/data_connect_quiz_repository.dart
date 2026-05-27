import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_attempt.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/data/quiz_stats.dart';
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
    // Quiz + questions are created inside a single Postgres transaction by the
    // createQuizWithQuestions Cloud Function. This also enforces that
    // creatorUserId is set from the verified auth token, never from client input.
    await FirebaseFunctions.instance
        .httpsCallable('createQuizWithQuestions')
        .call({
      'title': quiz.title,
      'description': quiz.description,
      'quizTime': quiz.quizTime,
      'questions': quiz.questions
          .map((q) => {
                'prompt': q.prompt,
                'rightAnswer': q.rightAnswer,
                'wrongAnswers': q.wrongAnswers,
              })
          .toList(),
    });
  }

  @override
  Future<void> saveAttempt(QuizAttempt attempt) async {
    final now = attempt.completed;
    final correct = attempt.answers.where((a) => a.correct).length;
    final attemptResult = await _connector.createQuizAttempt(
      quizId: attempt.quizId,
      finishTime: Timestamp(now.millisecondsSinceEpoch ~/ 1000, 0),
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

  Future<void> rateQuiz(String quizId, int rating) =>
      _connector.rateQuiz(quizId: quizId, rating: rating).execute();

  Future<void> updateMyQuizUsernames(String username) =>
      _connector.updateMyQuizUsernames(username: username).execute();

  Future<int?> getMyRatingForQuiz(String quizId) async {
    final result = await _connector.getMyRatingForQuiz(quizId: quizId).execute();
    final ratings = result.data.quizRatings;
    return ratings.isEmpty ? null : ratings.first.rating;
  }

  Future<List<QuizStats>> getMyPublishedQuizzes() async {
    final result = await _connector.getMyPublishedQuizzes().execute();
    return result.data.quizzes.map((q) {
      final attempts = q.quizAttempts_on_quiz;
      final ratings = q.quizRatings_on_quiz;

      final avgScore = attempts.isEmpty
          ? null
          : attempts.map((a) => a.numCorrect / a.numTotal).reduce((a, b) => a + b) /
              attempts.length;

      final avgRating = ratings.isEmpty
          ? null
          : ratings.map((r) => r.rating).reduce((a, b) => a + b) / ratings.length;

      return QuizStats(
        id: q.id,
        title: q.title,
        createdAt: q.createdAt.toDateTime(),
        attemptCount: attempts.length,
        avgScore: avgScore,
        avgRating: avgRating,
      );
    }).toList();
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

// Distinguishes cloud quizzes (UUID) from local quizzes (integer row ID).
extension QuizSourceExtension on Quiz {
  bool get isCloud => id != null && int.tryParse(id!) == null;
}
