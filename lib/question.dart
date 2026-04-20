class Question {
  final String prompt;
  final Map<int, String> wrongAnswers;
  final String rightAnswer;

  Question(this.prompt, this.wrongAnswers, this.rightAnswer);
}