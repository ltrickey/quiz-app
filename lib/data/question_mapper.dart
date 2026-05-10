import 'dart:convert';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/question_entity.dart';

class QuestionMapper {
  static Question toDomain(QuestionEntity entity) => Question(
    entity.prompt,
    List<String>.from(jsonDecode(entity.wrongAnswers)),
    entity.rightAnswer,
  );

  static QuestionEntity fromDomain(Question question, int quizId) => QuestionEntity(
    id: null,
    quizId: quizId,
    prompt: question.prompt,
    rightAnswer: question.rightAnswer,
    wrongAnswers: jsonEncode(question.wrongAnswers),
  );
}
