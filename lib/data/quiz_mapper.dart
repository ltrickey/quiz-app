import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_entity.dart';
import 'package:quiz_app/data/question_entity.dart';
import 'package:quiz_app/data/question_mapper.dart';

class QuizMapper {
  static Quiz toDomain(QuizEntity entity, List<QuestionEntity> questions) => Quiz(
    entity.title,
    entity.description,
    questions.map(QuestionMapper.toDomain).toList(),
    entity.quizTime,
  );

  static QuizEntity fromDomain(Quiz quiz) => QuizEntity(
    id: null,
    title: quiz.title,
    description: quiz.description,
    quizTime: quiz.quizTime,
  );
}
