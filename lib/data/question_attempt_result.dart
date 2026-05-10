class QuestionAttemptResult {
  final String prompt;
  final bool correct;

  // only save prompt and result
  QuestionAttemptResult({required this.prompt, required this.correct});
}
