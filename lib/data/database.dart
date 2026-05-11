// required package imports
import 'dart:async';
import 'package:floor/floor.dart';
import 'package:quiz_app/data/dao/question_attempt_dao.dart';
import 'package:quiz_app/data/entity/question_attempt_entity.dart';
import 'package:quiz_app/data/dao/quiz_attempt_dao.dart';
import 'package:quiz_app/data/entity/quiz_attempt_entity.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import 'dao/question_dao.dart';
import 'dao/quiz_dao.dart';

import 'entity/question_entity.dart';
import 'entity/quiz_entity.dart';


part 'database.g.dart'; // the generated code will be there

class DateTimeConverter extends TypeConverter<DateTime, int> {
  @override
  DateTime decode(int databaseValue) =>
      DateTime.fromMillisecondsSinceEpoch(databaseValue);

  @override
  int encode(DateTime value) => value.millisecondsSinceEpoch;
}

@TypeConverters([DateTimeConverter])
@Database(version: 1, entities: [QuestionEntity, QuizEntity, QuestionAttemptEntity, QuizAttemptEntity])
abstract class AppDatabase extends FloorDatabase {
  QuestionDao get questionDao;
  QuizDao get quizDao;
  QuizAttemptDao get quizAttemptDao;
  QuestionAttemptDao get questionAttemptDao;

  static Future<AppDatabase> getInstance() async {
    return await $FloorAppDatabase.databaseBuilder('quiz_app.db').build();
  }

  @transaction
  Future<void> saveQuizWithQuestions(
    QuizEntity quiz,
    List<QuestionEntity> Function(int quizId) buildQuestions,
  ) async {
    final quizId = await quizDao.insertQuiz(quiz);
    for (final q in buildQuestions(quizId)) {
      await questionDao.insertQuestion(q);
    }
  }

  @transaction
  Future<void> saveQuizAttemptWithAnswers(
    QuizAttemptEntity attempt,
    List<QuestionAttemptEntity> Function(int quizAttemptId) buildQuestions,
  ) async {
    final quizAttemptId = await quizAttemptDao.insertQuizAttempt(attempt);
    for (final q in buildQuestions(quizAttemptId)) {
      await questionAttemptDao.insertQuestionAttempt(q);
    }
  }


  
}
