import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthNotifier extends ChangeNotifier {
  final FirebaseAuth _auth;
  User? _user;
  User? get user => _user;
  bool get isSignedIn => _user != null;
  String? get displayName => _user?.displayName;

  AuthNotifier({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance {
    _auth.userChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
    // Force-refresh the JWT so Cloud Functions immediately see the new `name`
    // claim rather than the stale cached token.
    await _auth.currentUser?.getIdToken(true);
    _user = _auth.currentUser;
    notifyListeners();
  }

  Future<void> signOut() => _auth.signOut();
}
