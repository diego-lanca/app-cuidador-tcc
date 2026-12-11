import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AuthStatus { checking, signedOut, signedIn }

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance,
      super(AuthStatus.checking) {
    _session = _auth.authStateChanges().listen(
      (user) => emit(user == null ? AuthStatus.signedOut : AuthStatus.signedIn),
      onError: (_) => emit(AuthStatus.signedOut),
    );
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  late final StreamSubscription<User?> _session;
  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name);
    await _firestore.collection('usuarios').doc(user.uid).set({
      'uid': user.uid,
      'nome': name,
      'email': email,
      'fcmTokens': <String>[],
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> close() async {
    await _session.cancel();
    return super.close();
  }
}
