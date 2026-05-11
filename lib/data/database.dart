// required package imports
import 'dart:async';
import 'package:floor/floor.dart';
import 'package:quiz_app/data/question_attempt_entity.dart';
import 'package:quiz_app/data/quiz_attempt.dart';
import 'package:quiz_app/data/quiz_attempt_dao.dart';
import 'package:quiz_app/data/quiz_attempt_entity.dart';
import 'package:quiz_app/data/quiz_attempt_mapper.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:quiz_app/data/quiz_mapper.dart';
import 'package:quiz_app/data/quiz.dart';

import 'question_dao.dart';
import 'quiz_dao.dart';

import 'question_entity.dart';
import 'quiz_entity.dart';


part 'database.g.dart'; // the generated code will be there

@Database(version: 1, entities: [QuestionEntity, QuizEntity, QuestionAttemptEntity, QuizAttemptEntity])
abstract class AppDatabase extends FloorDatabase {
  QuestionDao get questionDao;
  QuizDao get quizDao;

  static Future<AppDatabase> getInstance() async {
    return await $FloorAppDatabase.databaseBuilder('quiz_app.db').build();
  }

  @transaction
  Future<void> saveQuizWithQuestions(Quiz quiz) async {
    final quizId = await quizDao.insertQuiz(QuizMapper.fromDomain(quiz));
    for (final question in quiz.questions) {
      await questionDao.insertQuestion(
        QuizMapper.questionFromDomain(question, quizId),
      );
    }
  }

  @transaction
  Future<void> saveQuizAttemptWithAnswers(QuizAttempt quizAttempt) async {
    final quizAttemptId = await QuizAttemptDao.insertQuizAttempt(QuizAttemptMapper.fromDomain(quizAttempt));
  }

@transaction
Future<void> saveQuizAttemptWithAnswers(QuizAttempt quizAttempt, int quizId) async {
  final quizAttemptId = await quizAttemptDao.insertQuizAttempt(
    QuizAttemptMapper.fromDomain(quizAttempt, quizId),
  );
  final questions = QuizAttemptMapper.questionsFromDomain(quizAttempt, quizAttemptId);
  for (final q in questions) {
    await questionAttemptDao.insertQuestionAttempt(q);
  }
}

  
}
