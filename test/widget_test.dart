/// Entry point for mock generation. Also holds pure unit tests that don't
/// need a widget tree.
///
/// After changing @GenerateMocks, regenerate with:
///   dart run build_runner build --delete-conflicting-outputs
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/quiz_repository.dart';
import 'package:quiz_app/data/quiz_stats.dart';

import 'test_helpers.dart';

@GenerateMocks([QuizRepository, DataConnectQuizRepository])
void main() {
  // ---------------------------------------------------------------------------
  // isCloud extension
  // ---------------------------------------------------------------------------

  test('isCloud: UUID without dashes is cloud', () {
    expect(Quiz('Q', '', [], null, cloudId).isCloud, isTrue);
  });

  test('isCloud: UUID with dashes is cloud', () {
    expect(
      Quiz('Q', '', [], null, '0fe572f0-44b6-47ea-b051-5e71eaf16059').isCloud,
      isTrue,
    );
  });

  test('isCloud: integer string ID is local', () {
    expect(Quiz('Q', '', [], null, '42').isCloud, isFalse);
  });

  test('isCloud: null ID is local', () {
    expect(Quiz('Q', '', []).isCloud, isFalse);
  });

  // ---------------------------------------------------------------------------
  // QuizStats — data class
  // ---------------------------------------------------------------------------

  test('QuizStats: constructs with required and optional fields', () {
    final stats = QuizStats(
      id: '1',
      title: 'Test Quiz',
      createdAt: DateTime(2026, 1, 1),
      attemptCount: 5,
      avgScore: 0.8,
      avgRating: 4.2,
    );
    expect(stats.id, '1');
    expect(stats.title, 'Test Quiz');
    expect(stats.attemptCount, 5);
    expect(stats.avgScore, 0.8);
    expect(stats.avgRating, 4.2);
  });

  test('QuizStats: optional fields default to null', () {
    final stats = QuizStats(
      id: '2',
      title: 'Empty',
      createdAt: DateTime(2026, 1, 1),
      attemptCount: 0,
    );
    expect(stats.avgScore, isNull);
    expect(stats.avgRating, isNull);
  });
}
