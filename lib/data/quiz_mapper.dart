import 'dart:convert';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/quiz_entity.dart';
import 'package:quiz_app/data/question_entity.dart';

class QuizMapper {
  static Quiz toDomain(QuizEntity entity, List<QuestionEntity> questions) => Quiz(
    entity.title,
    entity.description,
    questions.map(_questionToDomain).toList(),
    entity.quizTime,
  );

  static QuizEntity fromDomain(Quiz quiz) => QuizEntity(
    id: null,
    title: quiz.title,
    description: quiz.description,
    quizTime: quiz.quizTime,
  );

  static QuestionEntity questionFromDomain(Question question, int quizId) => QuestionEntity(
    id: null,
    quizId: quizId,
    prompt: question.prompt,
    rightAnswer: question.rightAnswer,
    wrongAnswers: jsonEncode(question.wrongAnswers),
  );

  static Question _questionToDomain(QuestionEntity entity) => Question(
    entity.prompt,
    List<String>.from(jsonDecode(entity.wrongAnswers)),
    entity.rightAnswer,
  );
}
