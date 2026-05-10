// required package imports
import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:quiz_app/data/question_mapper.dart';
import 'package:quiz_app/data/quiz_mapper.dart';
import 'package:quiz_app/data/quiz.dart';

import 'question_dao.dart';
import 'quiz_dao.dart';

import 'question_entity.dart';
import 'quiz_entity.dart';

part 'database.g.dart'; // the generated code will be there

@Database(version: 1, entities: [QuestionEntity, QuizEntity])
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
        QuestionMapper.fromDomain(question, quizId),
      );
    }
  }

  @transaction
  Future<void> saveQuizAttemptWithAnswers() async {

  }
}
