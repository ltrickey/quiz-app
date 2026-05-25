import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthNotifier extends ChangeNotifier {
  User? _user;
  User? get user => _user;
  bool get isSignedIn => _user != null;

  AuthNotifier() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) =>
      FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email, password: password);

  Future<void> signUp(String email, String password) =>
      FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email, password: password);

  Future<void> signOut() => FirebaseAuth.instance.signOut();
}
