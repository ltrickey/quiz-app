class Question {
  final String prompt;
  final Map<int, String> answers;
  final int correctIdx;

  Question(this.prompt, this.answers, this.correctIdx);
}