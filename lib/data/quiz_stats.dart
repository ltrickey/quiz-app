class QuizStats {
  final String id;
  final String title;
  final DateTime createdAt;
  final int attemptCount;
  final double? avgScore;   // null when no attempts recorded
  final double? avgRating;  // null when no ratings recorded

  const QuizStats({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.attemptCount,
    this.avgScore,
    this.avgRating,
  });
}
