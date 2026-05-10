import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/quiz.dart';

const String quizTitle = 'Quiz Title';
const String desc = 'A quiz Description';
const String prompt = 'What would you like?';
const List<String> wrongAnswers = ["yes", "no", "why?"];
const String rightAnswer = "Anything at all";

// Can be constructed with a prompt, wrong answers, and right answer
// wrongAnswers always has exactly 3 entries
void main() {
  test("A Question can be constructed with a prompt, "
      "three wrong answers and one right answer", () {
    Question textQuestion = Question(prompt, wrongAnswers, rightAnswer);
    expect(textQuestion, isA<Question>());
  });

  test("A Quiz can be constructed with a title, "
      "a description and list of questions", () {
    Quiz testQuiz = Quiz(quizTitle, desc,
        [Question(prompt, wrongAnswers, rightAnswer)]);
    expect(testQuiz, isA<Quiz>());
  });

  test("A Quiz's numQuestions should return the correct number of questions'", () {
    Quiz testQuiz = Quiz(quizTitle, desc,
        [Question(prompt, wrongAnswers, rightAnswer)]);
    int numQuestions = testQuiz.numQuestions;
    expect(1, numQuestions);
  });


}