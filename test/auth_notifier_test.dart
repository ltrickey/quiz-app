/// Unit tests for AuthNotifier.
///
/// Uses FakeFirebaseAuth (a StreamController-backed fake) to control auth
/// state without touching the Firebase platform plugin.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/data/auth_notifier.dart';

import 'test_helpers.dart';

void main() {
  late FakeFirebaseAuth fakeAuth;
  late AuthNotifier notifier;

  setUp(() {
    fakeAuth = FakeFirebaseAuth();
    notifier = AuthNotifier(auth: fakeAuth);
  });

  tearDown(() {
    notifier.dispose();
    fakeAuth.dispose();
  });

  test('isSignedIn is false before any user is emitted', () {
    expect(notifier.isSignedIn, isFalse);
    expect(notifier.user, isNull);
    expect(notifier.displayName, isNull);
  });

  test('isSignedIn becomes true when a user is emitted', () async {
    bool notified = false;
    notifier.addListener(() => notified = true);

    fakeAuth.emitUser(FakeUser(displayName: 'Alice', email: 'alice@example.com'));
    await Future<void>.delayed(Duration.zero); // let stream deliver

    expect(notifier.isSignedIn, isTrue);
    expect(notified, isTrue);
  });

  test('displayName reflects the signed-in user', () async {
    fakeAuth.emitUser(FakeUser(displayName: 'Alice', email: 'alice@example.com'));
    await Future<void>.delayed(Duration.zero);

    expect(notifier.displayName, 'Alice');
  });

  test('displayName is null when user has no displayName set', () async {
    fakeAuth.emitUser(FakeUser(email: 'alice@example.com'));
    await Future<void>.delayed(Duration.zero);

    expect(notifier.displayName, isNull);
  });

  test('isSignedIn becomes false when sign-out is emitted', () async {
    fakeAuth.emitUser(FakeUser(email: 'alice@example.com'));
    await Future<void>.delayed(Duration.zero);
    expect(notifier.isSignedIn, isTrue);

    fakeAuth.emitUser(null);
    await Future<void>.delayed(Duration.zero);

    expect(notifier.isSignedIn, isFalse);
    expect(notifier.user, isNull);
  });

  test('updateDisplayName calls through to the current user', () async {
    final user = FakeUser(displayName: 'Alice', email: 'alice@example.com');
    fakeAuth.emitUser(user);
    await Future<void>.delayed(Duration.zero);

    await notifier.updateDisplayName('Bob');

    expect(user.displayName, 'Bob');
  });

  test('updateDisplayName notifies listeners', () async {
    final user = FakeUser(displayName: 'Alice', email: 'alice@example.com');
    fakeAuth.emitUser(user);
    await Future<void>.delayed(Duration.zero);

    int notifyCount = 0;
    notifier.addListener(() => notifyCount++);

    await notifier.updateDisplayName('Bob');

    expect(notifyCount, 1);
  });

  test('signOut calls through to FirebaseAuth', () async {
    fakeAuth.emitUser(FakeUser(email: 'alice@example.com'));
    await Future<void>.delayed(Duration.zero);
    expect(notifier.isSignedIn, isTrue);

    await notifier.signOut();
    await Future<void>.delayed(Duration.zero);

    expect(notifier.isSignedIn, isFalse);
  });
}
