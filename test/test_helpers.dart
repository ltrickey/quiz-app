import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:mockito/mockito.dart';

/// Fake FirebaseAuth that uses a StreamController so tests can control
/// auth state without touching the Firebase platform plugin.
class FakeFirebaseAuth extends Fake implements FirebaseAuth {
  final _controller = StreamController<User?>.broadcast();
  User? _currentUser;

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  Stream<User?> userChanges() => _controller.stream;

  @override
  User? get currentUser => _currentUser;

  /// Emits [user] as the signed-in user (or null to sign out).
  void emitUser(User? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<void> signOut() async => emitUser(null);

  @override
  Future<UserCredential> signInWithEmailAndPassword(
          {required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> createUserWithEmailAndPassword(
          {required String email, required String password}) =>
      throw UnimplementedError();

  void dispose() => _controller.close();
}

/// Fake User with mutable displayName so updateDisplayName can be verified.
class FakeUser extends Fake implements User {
  String? _displayName;
  @override
  String? get displayName => _displayName;

  final String? _email;
  @override
  String? get email => _email;

  FakeUser({String? displayName, String? email})
      : _displayName = displayName,
        _email = email;

  @override
  Future<void> updateDisplayName(String? displayName) async {
    _displayName = displayName;
  }

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async => 'fake-token';
}
